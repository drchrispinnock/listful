import Foundation
import Testing
@testable import ListfulCore

@Suite struct LinksTests {
    private func found(_ text: String) -> [String] {
        Links.find(in: text).map { (text as NSString).substring(with: $0.range) }
    }

    @Test func webLinksAreFound() {
        #expect(found("Read https://example.org/a?b=1#c now") == ["https://example.org/a?b=1#c"])
        #expect(found("http://a.com and HTTPS://b.com/x") == ["http://a.com", "HTTPS://b.com/x"])
        #expect(Links.find(in: "go https://example.org").first?.url == URL(string: "https://example.org"))
    }

    @Test func surroundingPunctuationIsLeftOut() {
        #expect(found("See https://example.org.") == ["https://example.org"])
        #expect(found("(see https://example.org/x)") == ["https://example.org/x"])
        #expect(found("https://en.wikipedia.org/wiki/Foo_(bar)") == ["https://en.wikipedia.org/wiki/Foo_(bar)"])
        #expect(found("[docs](https://example.org/docs)") == ["https://example.org/docs"])
        #expect(found("<https://example.org>") == ["https://example.org"])
        #expect(found("\"https://example.org\", then") == ["https://example.org"])
    }

    @Test func thingsThatArentLinksAreNot() {
        #expect(found("example.org") == [])
        #expect(found("https://") == [])
        #expect(found("ftp://example.org") == [])
        #expect(found("xhttps://example.org") == [])
    }

    @Test func offsetsAreUTF16() {
        let text = "☕️ 🎉 https://example.org"
        let link = Links.find(in: text)[0]
        #expect(link.range.location == (text as NSString).range(of: "https").location)
        #expect(Links.link(at: link.range.location + 3, in: text) == URL(string: "https://example.org"))
        #expect(Links.link(at: 0, in: text) == nil)
    }
}

@Suite struct AttributedLinksTests {
    @Test func linksBecomeLinkRuns() {
        let text = Links.attributed("See https://example.org now")
        let links = text.runs.compactMap(\.link)
        #expect(links == [URL(string: "https://example.org")!])
        #expect(String(text.characters) == "See https://example.org now")
    }
}
