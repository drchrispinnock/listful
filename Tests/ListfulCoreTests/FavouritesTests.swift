import Foundation
import Testing
@testable import ListfulCore

/// Lists pinned to the top of the sidebar, kept in `.listful-favourites`.
@Suite struct FavouritesTests {
    let folder = FileManager.default.temporaryDirectory.appending(path: "FavouritesTests-\(UUID().uuidString)")

    func cleanUp() {
        try? FileManager.default.removeItem(at: folder)
    }

    @Test func textRoundTripsAndDropsBlanksAndRepeats() {
        let favourites = Favourites(text: "Shopping.md\n\n  Work/Plan.md \nShopping.md\n")
        #expect(favourites.paths == ["Shopping.md", "Work/Plan.md"])
        #expect(favourites.text == "Shopping.md\nWork/Plan.md\n")
        #expect(Favourites(text: favourites.text) == favourites)
        #expect(Favourites().text == "")
    }

    @Test func pinUnpinAndRename() {
        var f = Favourites()
        f.pin("a.md")
        f.pin("Work/b.md")
        f.pin("a.md")
        #expect(f.paths == ["a.md", "Work/b.md"])
        f.rename("a.md", to: "c.md")
        #expect(f.paths == ["c.md", "Work/b.md"])
        f.renameFolder("Work", to: "Jobs")
        #expect(f.paths == ["c.md", "Jobs/b.md"])
        f.unpinFolder("Jobs")
        #expect(f.paths == ["c.md"])
        f.unpin("c.md")
        #expect(f.paths.isEmpty)
    }

    @Test func renamingOntoAnotherFavouriteKeepsOne() {
        var f = Favourites(paths: ["a.md", "b.md"])
        f.rename("a.md", to: "b.md")
        #expect(f.paths == ["b.md"])
    }

    @Test func pathsAreRelativeToTheFolder() {
        let folder = URL(filePath: "/x/Lists/", directoryHint: .isDirectory)
        #expect(Favourites.path(of: URL(filePath: "/x/Lists/a.md"), in: folder) == "a.md")
        #expect(Favourites.path(of: URL(filePath: "/x/Lists/Work/b.md"), in: folder) == "Work/b.md")
        #expect(Favourites.path(of: URL(filePath: "/x/Lists/Work/", directoryHint: .isDirectory), in: folder) == "Work")
        #expect(Favourites.path(of: URL(filePath: "/x/Other/a.md"), in: folder) == nil)
        #expect(Favourites.path(of: URL(filePath: "/x/ListsX/a.md"), in: folder) == nil)
        #expect(Favourites.path(of: folder, in: folder) == nil)
    }

    @Test func listsComeOutInPinnedOrderAndMissingOnesAreLeftOut() {
        let folder = URL(filePath: "/x/Lists")
        let a = folder.appending(path: "a.md"), b = folder.appending(path: "Work/b.md")
        let f = Favourites(paths: ["Work/b.md", "gone.md", "a.md"])
        #expect(f.lists(among: [a, b], in: folder) == [b, a])
    }

    @Test func updateReadsTheFileAfresh() throws {
        defer { cleanUp() }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        #expect(try Favourites.load(in: folder) == Favourites())
        try Favourites.update(in: folder) { $0.pin("a.md") }
        // Another device pins b meanwhile.
        try "a.md\nb.md\n".write(to: Favourites.fileURL(in: folder), atomically: true, encoding: .utf8)
        let result = try Favourites.update(in: folder) { $0.pin("c.md") }
        #expect(result.paths == ["a.md", "b.md", "c.md"])
        #expect(try Favourites.load(in: folder) == result)
    }

    @Test func theFileIsntAList() throws {
        defer { cleanUp() }
        let library = TaskLibrary(folderURL: folder)
        try library.ensureFolderExists()
        try Favourites.update(in: folder) { $0.pin("a.md") }
        #expect(try library.lists().isEmpty)
    }

    @Test func anUndownloadedFileIsntWrittenOver() throws {
        defer { cleanUp() }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data().write(to: TaskLibrary.placeholderURL(for: Favourites.fileURL(in: folder)))
        #expect(throws: MarkdownFileStoreError.self) { try Favourites.update(in: folder) { $0.pin("a.md") } }
        #expect(!FileManager.default.fileExists(atPath: Favourites.fileURL(in: folder).path))
    }
}

/// Favourites from outside the lists folder (a Mac's linked files).
@Suite struct OutsideFavouritesTests {
    let folder = URL(filePath: "/Users/me/Lists/", directoryHint: .isDirectory)
    let home = URL(filePath: "/Users/me/", directoryHint: .isDirectory)

    @Test func entriesAreFolderRelativeThenHomeThenFull() {
        #expect(Favourites.entry(for: URL(filePath: "/Users/me/Lists/Work/A.md"), in: folder, home: home) == "Work/A.md")
        #expect(Favourites.entry(for: URL(filePath: "/Users/me/Dropbox/Plan.md"), in: folder, home: home) == "~/Dropbox/Plan.md")
        #expect(Favourites.entry(for: URL(filePath: "/Volumes/X/Plan.md"), in: folder, home: home) == "/Volumes/X/Plan.md")
    }

    @Test func outsideListsAreShownWhenPresentAndHiddenOtherwise() {
        let favourites = Favourites(paths: ["~/Dropbox/Plan.md", "A.md", "/Volumes/X/Gone.md", "~/Elsewhere.md"])
        let lists = [URL(filePath: "/Users/me/Lists/A.md"), URL(filePath: "/Users/me/Dropbox/Plan.md")]
        #expect(favourites.lists(among: lists, in: folder, home: home) == [lists[1], lists[0]])
        // Without a home (iOS), only lists in the folder are found.
        #expect(favourites.lists(among: lists, in: folder) == [lists[0]])
    }
}
