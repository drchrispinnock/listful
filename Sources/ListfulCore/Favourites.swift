import Foundation

/// Lists pinned to the top of the sidebar. They're kept in a small hidden
/// file in the lists folder (`.listful-favourites`), one list per line as a
/// path relative to the folder (`Shopping.md`, `Work/Plan.md`,
/// `Templates/Daily.md`), so they sync through iCloud Drive like the lists
/// and every device shows the same ones, in the order they were pinned.
///
/// A line naming a list that isn't there (renamed or trashed on another
/// device, or not synced yet) is kept but not shown.
public struct Favourites: Equatable, Sendable {
    public static let fileName = ".listful-favourites"

    public private(set) var paths: [String]

    public init(paths: [String] = []) {
        var seen: Set<String> = []
        self.paths = paths.filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    public init(text: String) {
        self.init(paths: text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) })
    }

    public var text: String {
        paths.isEmpty ? "" : paths.joined(separator: "\n") + "\n"
    }

    public func contains(_ path: String) -> Bool { paths.contains(path) }

    public mutating func pin(_ path: String) {
        if !paths.contains(path) { paths.append(path) }
    }

    public mutating func unpin(_ path: String) {
        paths.removeAll { $0 == path }
    }

    /// Follows a list's rename, keeping its place.
    public mutating func rename(_ old: String, to new: String) {
        guard let i = paths.firstIndex(of: old) else { return }
        if paths.contains(new) { paths.remove(at: i) } else { paths[i] = new }
    }

    /// Follows a subfolder's rename (`Old` to `New`) for every list in it.
    public mutating func renameFolder(_ old: String, to new: String) {
        let oldPrefix = old + "/", newPrefix = new + "/"
        paths = Favourites(paths: paths.map {
            $0.hasPrefix(oldPrefix) ? newPrefix + $0.dropFirst(oldPrefix.count) : $0
        }).paths
    }

    /// Drops a trashed subfolder's lists.
    public mutating func unpinFolder(_ folder: String) {
        paths.removeAll { $0.hasPrefix(folder + "/") }
    }

    /// `url`'s path relative to `folder`, or nil if it isn't inside it.
    /// A folder's URL gives its path without the trailing slash.
    public static func path(of url: URL, in folder: URL) -> String? {
        var base = folder.standardizedFileURL.path
        if !base.hasSuffix("/") { base += "/" }
        var path = url.standardizedFileURL.path
        if path.hasSuffix("/") { path.removeLast() }
        guard path.hasPrefix(base), path.count > base.count else { return nil }
        return String(path.dropFirst(base.count))
    }

    /// Picks out the favourites among `lists` (URLs as the sidebar has them,
    /// so they compare equal to its rows), in pinned order.
    public func lists(among lists: [URL], in folder: URL) -> [URL] {
        var byPath: [String: URL] = [:]
        for url in lists {
            if let path = Self.path(of: url, in: folder), byPath[path] == nil { byPath[path] = url }
        }
        return paths.compactMap { byPath[$0] }
    }

    // MARK: - The file

    public static func fileURL(in folder: URL) -> URL {
        folder.appending(path: fileName)
    }

    /// Reads the folder's favourites; none if there's no file. Throws
    /// `MarkdownFileStoreError.notDownloaded` while iCloud hasn't brought it
    /// to this device, so nobody writes over it meanwhile.
    public static func load(in folder: URL) throws -> Favourites {
        try MarkdownFileStore(fileURL: fileURL(in: folder)).readText().map(Favourites.init(text:)) ?? Favourites()
    }

    /// Reads the file afresh, applies `change` and writes it back if that
    /// changed anything, so a pin made on another device since the last read
    /// isn't lost. Returns the result.
    @discardableResult
    public static func update(in folder: URL, _ change: (inout Favourites) -> Void) throws -> Favourites {
        let current = try load(in: folder)
        var changed = current
        change(&changed)
        if changed != current {
            try MarkdownFileStore(fileURL: fileURL(in: folder)).writeText(changed.text)
        }
        return changed
    }
}
