import Foundation

/// Web links in a task's text, which the apps show as links and open when
/// clicked: anything starting `http://` or `https://`, up to the next space.
/// Punctuation after a link (“see https://x.org.”) and a closing bracket
/// that wasn't opened inside it (“(https://x.org)”) aren't part of it.
public enum Links {
    public struct Link: Equatable, Sendable {
        /// Where the link is in the text, in UTF-16 units (as AppKit and UIKit count).
        public let range: NSRange
        public let url: URL
    }

    public static func find(in text: String) -> [Link] {
        let string = text as NSString
        var links: [Link] = []
        var searchFrom = 0
        while searchFrom < string.length {
            let rest = NSRange(location: searchFrom, length: string.length - searchFrom)
            let start = string.range(of: "https?://", options: [.regularExpression, .caseInsensitive], range: rest)
            guard start.location != NSNotFound else { break }
            // Not in the middle of a word ("xhttp://").
            if start.location > 0, isWordCharacter(string.character(at: start.location - 1)) {
                searchFrom = start.location + start.length
                continue
            }
            var end = start.location + start.length
            while end < string.length, !isSpace(string.character(at: end)) { end += 1 }
            end = trimmedEnd(string, from: start.location, to: end)
            searchFrom = max(end, start.location + start.length)
            guard end > start.location + start.length,
                  let url = URL(string: string.substring(with: NSRange(location: start.location, length: end - start.location))),
                  url.host?.isEmpty == false
            else { continue }
            links.append(Link(range: NSRange(location: start.location, length: end - start.location), url: url))
        }
        return links
    }

    /// The link at `index` (UTF-16) in `text`, if there is one.
    public static func link(at index: Int, in text: String) -> URL? {
        find(in: text).first { NSLocationInRange(index, $0.range) }?.url
    }

    /// `text` with its web links as links, for SwiftUI's `Text`.
    public static func attributed(_ text: String) -> AttributedString {
        var string = AttributedString(text)
        for link in find(in: text) {
            guard let range = Range(link.range, in: text),
                  let lower = AttributedString.Index(range.lowerBound, within: string),
                  let upper = AttributedString.Index(range.upperBound, within: string)
            else { continue }
            string[lower..<upper].link = link.url
        }
        return string
    }

    private static func trimmedEnd(_ string: NSString, from start: Int, to end: Int) -> Int {
        var end = end
        let closers: [unichar: unichar] = [0x29: 0x28, 0x5D: 0x5B, 0x7D: 0x7B]  // ) ] }
        let trailing = Set(".,;:!?'\"*_>".utf16)
        while end > start {
            let last = string.character(at: end - 1)
            if trailing.contains(last) {
                end -= 1
            } else if let opener = closers[last] {
                let body = string.substring(with: NSRange(location: start, length: end - start)).utf16
                guard body.filter({ $0 == last }).count > body.filter({ $0 == opener }).count else { break }
                end -= 1
            } else {
                break
            }
        }
        return end
    }

    private static func isSpace(_ c: unichar) -> Bool {
        guard let scalar = Unicode.Scalar(c) else { return false }
        return CharacterSet.whitespacesAndNewlines.contains(scalar) || c == 0x3C  // <
    }

    private static func isWordCharacter(_ c: unichar) -> Bool {
        guard let scalar = Unicode.Scalar(c) else { return false }
        return CharacterSet.alphanumerics.contains(scalar)
    }
}
