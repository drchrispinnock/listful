import Foundation
import Testing
@testable import ListfulCore

/// Due dates on tasks, and the Scheduled smart list built from them.
@Suite struct ScheduledTasksTests {
    let today = DueDate("2026-12-04")!

    @Test func dueDateParsesAndPrints() {
        #expect(DueDate("2026-12-04")?.description == "2026-12-04")
        #expect(DueDate("2026-02-30") == nil)
        #expect(DueDate("2026-2-3") == nil)
        #expect(DueDate("someday") == nil)
        #expect(today.adding(days: 28) == DueDate("2027-01-01"))
        #expect(DueDate("2027-01-01")!.days(from: today) == 28)
        #expect(today < today.adding(days: 1))
    }

    @Test func labels() {
        let locale = Locale(identifier: "en_GB")
        #expect(today.label(today: today, locale: locale) == "Today")
        #expect(today.adding(days: 1).label(today: today, locale: locale) == "Tomorrow")
        #expect(today.adding(days: -1).label(today: today, locale: locale) == "Yesterday")
        #expect(today.adding(days: 3).label(today: today, locale: locale) == "Monday")
        #expect(today.adding(days: 7).label(today: today, locale: locale) == "Fri 11 Dec")
        #expect(today.adding(days: 28).label(today: today, locale: locale) == "Fri, 1 Jan 2027")
    }

    @Test func dueDateRoundTripsInTheMarker() {
        let text = """
            - [ ] Pay rent <!-- listful: due=2026-12-10 -->
              - [x] Find chequebook <!-- listful: due=2026-12-08 collapsed -->
                - [ ] Look in drawer
            - [x] Old <!-- listful: due=2026-11-01 decrufted -->
            - [ ] No date

            """
        let outline = MarkdownCodec.decode(text)
        #expect(outline.items[0].due == DueDate("2026-12-10"))
        #expect(outline.items[1].due == DueDate("2026-12-08"))
        #expect(outline.items[1].isCollapsed)
        #expect(outline.items[3].state == .decrufted)
        #expect(outline.items[4].due == nil)
        #expect(MarkdownCodec.encode(outline) == text)
    }

    @Test func badDateIsIgnoredAndHeadingsHaveNone() {
        let outline = MarkdownCodec.decode("- [ ] A <!-- listful: due=tomorrow -->\n")
        #expect(outline.items[0].due == nil)
        #expect(outline.items[0].title == "A")
        var o = Outline(items: [TaskItem(title: "H", headingLevel: 2, due: today), TaskItem(title: "T", due: today)])
        #expect(o.items[0].due == nil)
        o.setDue(today, at: 0)
        #expect(o.items[0].due == nil)
        _ = o.makeHeading(level: 1, at: 1)
        #expect(o.items[1].due == nil)
    }

    @Test func returnSplitDoesNotCopyTheDate() {
        var o = Outline(items: [TaskItem(title: "Pay rent", due: today)])
        let (new, _) = o.returnKey(at: 0)
        #expect(o.items[0].due == today)
        #expect(o.items[new].due == nil)
    }

    @Test func expandAncestorsShowsATask() {
        var o = MarkdownCodec.decode("""
            ## Work <!-- listful: collapsed -->

            - [ ] A <!-- listful: collapsed -->
              - [ ] B <!-- listful: collapsed -->
                - [ ] C
            """)
        o.expandAncestors(of: 3)
        #expect(o.visibleIndices(showDecrufted: false) == [0, 1, 2, 3])
        #expect(o.items[3].isCollapsed == false)
    }

    @Test func findsDatedTasksWithTheirParents() {
        let url = URL(filePath: "/tmp/Work.md")
        let outline = MarkdownCodec.decode("""
            - [ ] Project
              - [ ] Draft <!-- listful: due=2026-12-05 -->
            - [x] Hidden <!-- listful: decrufted -->
              - [ ] Under hidden <!-- listful: due=2026-12-05 -->

            ## Later

            - [x] Shipped <!-- listful: due=2026-12-04 -->
            """)
        let tasks = ScheduledTasks.tasks(in: outline, list: url)
        #expect(tasks.map(\.title) == ["Draft", "Shipped"])
        #expect(tasks[0].parents == ["Project"])
        #expect(tasks[1].parents == [])
        #expect(tasks[1].isDone)
    }

    @Test func subtasksComeWithTheirDatedTask() {
        let url = URL(filePath: "/tmp/Work.md")
        let outline = MarkdownCodec.decode("""
            - [ ] Trip <!-- listful: due=2026-12-02 -->
              - [ ] Pack
                - [x] Socks
              - [ ] Book train <!-- listful: due=2026-12-06 -->
                - [ ] Find card
              - [x] Gone <!-- listful: decrufted -->
                - [ ] Under gone
              - [ ] Tickets
            - [ ] Undated
              - [ ] Child of undated
            """)
        let tasks = ScheduledTasks.tasks(in: outline, list: url)
        #expect(tasks.map(\.title) == ["Trip", "Pack", "Socks", "Book train", "Find card", "Tickets"])
        #expect(tasks.map(\.isDated) == [true, false, false, true, false, false])
        #expect(tasks.map(\.depth) == [0, 1, 2, 0, 1, 1])
        #expect(tasks.map(\.due.description)
            == ["2026-12-02", "2026-12-02", "2026-12-02", "2026-12-06", "2026-12-06", "2026-12-02"])

        let groups = ScheduledTasks.groups(tasks, today: today)
        #expect(groups.map { $0.tasks.map(\.title) } == [["Trip", "Pack", "Socks", "Tickets"], ["Book train", "Find card"]])
        // Only dated tasks count towards the badge.
        #expect(ScheduledTasks.dueCount(tasks, today: today) == 1)

        // Subtasks go when their (overdue) dated task is done.
        var done = tasks
        done[0].state = .done
        #expect(ScheduledTasks.groups(done, today: today).map { $0.tasks.map(\.title) } == [["Book train", "Find card"]])

        // A subtask is found again as undated.
        #expect(ScheduledTasks.locate(tasks[1], in: outline) == 1)
    }

    @Test func changingADateMovesTheSubtasks() {
        let url = URL(filePath: "/tmp/Work.md")
        let tasks = ScheduledTasks.tasks(in: MarkdownCodec.decode("""
            - [ ] Trip <!-- listful: due=2026-12-02 -->
              - [ ] Pack
                - [ ] Socks
            - [ ] Rent <!-- listful: due=2026-12-02 -->
            """), list: url)
        let moved = ScheduledTasks.changingDue(tasks, of: tasks[0], to: today)
        #expect(moved.map(\.due) == [today, today, today, DueDate("2026-12-02")!])
        let dated = ScheduledTasks.changingDue(tasks, of: tasks[1], to: today)
        #expect(dated.map(\.isDated) == [true, true, false, true])
        #expect(dated.map(\.depth) == [0, 0, 1, 0])
        #expect(dated.map(\.due) == [DueDate("2026-12-02")!, today, today, DueDate("2026-12-02")!])
        #expect(ScheduledTasks.changingDue(tasks, of: tasks[0], to: nil).map(\.title) == ["Rent"])
        #expect(ScheduledTasks.changingDue(tasks, of: tasks[1], to: nil) == tasks)
    }

    @Test func groupsByDayWithOverdueFirst() {
        let url = URL(filePath: "/tmp/L.md")
        func task(_ i: Int, _ due: String, done: Bool = false) -> ScheduledTask {
            ScheduledTask(list: url, index: i, title: "t\(i)", state: done ? .done : .open, due: DueDate(due)!)
        }
        let tasks = [
            task(0, "2026-12-06"), task(1, "2026-12-02"), task(2, "2026-12-04", done: true),
            task(3, "2026-11-20"), task(4, "2026-12-01", done: true), task(5, "2026-12-04"),
            task(6, "2026-12-06"),
        ]
        let groups = ScheduledTasks.groups(tasks, today: today)
        #expect(groups.map(\.kind) == [.overdue, .day(today), .day(DueDate("2026-12-06")!)])
        #expect(groups[0].tasks.map(\.index) == [3, 1])
        #expect(groups[1].tasks.map(\.index) == [2, 5])
        #expect(groups[2].tasks.map(\.index) == [0, 6])
        #expect(groups[0].title(today: today, locale: Locale(identifier: "en_GB")) == "Overdue")
        #expect(ScheduledTasks.dueCount(tasks, today: today) == 3)
    }

    @Test func locatesAMovedTask() {
        let url = URL(filePath: "/tmp/L.md")
        let task = ScheduledTask(list: url, index: 0, title: "B", state: .open, due: today)
        let outline = Outline(items: [
            TaskItem(title: "New"), TaskItem(title: "B"), TaskItem(title: "B", due: today), TaskItem(title: "B", due: today),
        ])
        #expect(ScheduledTasks.locate(task, in: outline) == 2)
        #expect(ScheduledTasks.locate(task, in: Outline(items: [TaskItem(title: "C")])) == nil)
    }

    @Test func setsDoneAndDueInTheFile() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "ScheduledTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "L.md")
        try "# L\n\n- [ ] Other\n- [ ] Pay <!-- listful: due=2026-12-04 -->\n".write(to: url, atomically: true, encoding: .utf8)

        let found = ScheduledTasks.scan([url, folder.appending(path: "Missing.md")])
        #expect(found.count == 1)
        #expect(try ScheduledTasks.setDone(true, found[0]))
        #expect(try String(contentsOf: url, encoding: .utf8)
            == "# L\n\n- [ ] Other\n- [x] Pay <!-- listful: due=2026-12-04 -->\n")
        #expect(try ScheduledTasks.setDue(today.adding(days: 1), found[0]))
        #expect(try String(contentsOf: url, encoding: .utf8)
            == "# L\n\n- [ ] Other\n- [x] Pay <!-- listful: due=2026-12-05 -->\n")
        // It's now due another day, so it isn't the task that was found.
        #expect(try ScheduledTasks.setDone(false, found[0]) == false)
    }
}
