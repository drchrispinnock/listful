import ListfulCore
import SwiftUI
import UIKit

/// A row's editable text: a self-sizing `UITextView` that wraps long tasks.
/// SwiftUI's vertical `TextField` inserts Return as a line break before the
/// app sees it (the new row then showed a stray blank line), so this catches
/// line breaks in `shouldChangeTextIn` instead and hands them to
/// `ListDocument.setTitle`, which splits the row there (a paste of several
/// lines splits at each). Focus moves by `becomeFirstResponder` straight to
/// the new row's view, which keeps the keyboard up.
struct TaskTextView: UIViewRepresentable {
    let id: UUID
    let text: String
    let font: UIFont
    let isDimmed: Bool
    /// True while the document asks for this row to take focus.
    let wantsFocus: Bool
    let document: ListDocument

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.isScrollEnabled = false
        view.backgroundColor = .clear
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.adjustsFontForContentSizeCategory = true
        view.delegate = context.coordinator
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.openLink(_:)))
        tap.delegate = context.coordinator
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.parent = self
        if view.text != text && view.markedTextRange == nil { view.text = text }
        if view.markedTextRange == nil { style(view) }
        if wantsFocus && !view.isFirstResponder {
            // The view may not be in the window yet on the pass that made it.
            DispatchQueue.main.async { [document, id] in
                guard view.window != nil, document.focusRequest == id else { return }
                view.becomeFirstResponder()
                document.focusRequest = nil
            }
        }
    }

    /// The font and colour, with web links coloured and underlined: a tap on
    /// one opens it, unless the row is being edited (`Coordinator.openLink`).
    func style(_ view: UITextView) {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: isDimmed ? UIColor.secondaryLabel : UIColor.label]
        let storage = view.textStorage
        storage.beginEditing()
        storage.setAttributes(attributes, range: NSRange(location: 0, length: storage.length))
        for link in Links.find(in: storage.string) {
            storage.addAttributes([.foregroundColor: UIColor.link, .underlineStyle: NSUnderlineStyle.single.rawValue], range: link.range)
        }
        storage.endEditing()
        view.typingAttributes = attributes
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 320
        let height = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
        return CGSize(width: width, height: max(height, font.lineHeight))
    }

    @MainActor final class Coordinator: NSObject, UITextViewDelegate, UIGestureRecognizerDelegate {
        var parent: TaskTextView

        init(_ parent: TaskTextView) { self.parent = parent }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            guard text.contains(where: \.isNewline), let swiftRange = Range(range, in: textView.text) else { return true }
            let edited = textView.text.replacingCharacters(in: swiftRange, with: text)
            parent.document.setTitle(edited, for: parent.id)
            textView.text = parent.document.title(of: parent.id) ?? ""
            return false
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.document.setTitle(textView.text, for: parent.id)
            if textView.markedTextRange == nil { parent.style(textView) }
        }

        /// The web link under a tap on a row that isn't being edited.
        private func link(for tap: UIGestureRecognizer) -> URL? {
            guard let view = tap.view as? UITextView, !view.isFirstResponder else { return nil }
            let point = tap.location(in: view)
            guard let position = view.closestPosition(to: point) else { return nil }
            let index = view.offset(from: view.beginningOfDocument, to: position)
            for link in Links.find(in: view.text) where link.range.location <= index && index <= NSMaxRange(link.range) {
                guard let start = view.position(from: view.beginningOfDocument, offset: link.range.location),
                      let end = view.position(from: start, offset: link.range.length),
                      let range = view.textRange(from: start, to: end)
                else { continue }
                if view.selectionRects(for: range).contains(where: { $0.rect.insetBy(dx: -4, dy: -4).contains(point) }) {
                    return link.url
                }
            }
            return nil
        }

        @objc func openLink(_ tap: UITapGestureRecognizer) {
            if let url = link(for: tap) { UIApplication.shared.open(url) }
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            link(for: gestureRecognizer) != nil
        }

        // The text view's own taps (which start editing) wait to see if this was a link.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer
        ) -> Bool {
            other.view === gestureRecognizer.view && other is UITapGestureRecognizer
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            parent.document.focusedID = parent.id
            parent.document.editingID = parent.id
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            if parent.document.editingID == parent.id { parent.document.editingID = nil }
        }
    }
}
