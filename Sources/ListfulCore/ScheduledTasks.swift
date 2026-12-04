import Foundation

/// A task with a due date, as the Scheduled smart list shows it: found in
/// one of the lists, and pointing back at it.
public struct ScheduledTask: Identifiable, Hashable, Sendable {
    /// The list the task is in.
    public let list: URL
    /// Its index in that list's outline when it was read, a hint for
    /// finding it again (see `ScheduledTasks.locate`).
    public let index: Int
    public let title: String
    public let state: TaskState
    public let due: DueDate
    /// The titles of the tasks it's under, outermost first, for context.
    public let parents: [String]

    public var id: String { "\(list.path)#\(index)" }
    public var isDone: Bool { state != .open }

    public init(list: URL, index: Int, title: String, state: TaskState, due: DueDate, parents: [String] = []) {
        self.list = list
        self.index = index
        self.title = title
        self.state = state
        self.due = due
        self.parents = parents
    }
}

/// The Scheduled smart list: every task with a due date across the lists,
/// grouped by day. Open tasks show whenever they're due; done ones only
/// from today on, so a task ticked off today stays (ticked) until tomorrow,
/// and overdue ones that are done drop away.
public enum ScheduledTasks {
    /// A run of tasks under one heading: those overdue, or those due on one day.
    public struct Group: Identifiable, Hashable, Sendable {
        public enum Kind: Hashable, Sendable {
            case overdue
            case day(DueDate)
        }
        public let kind: Kind
        public let tasks: [ScheduledTask]
        public var id: Kind { kind }

        public func title(today: DueDate, locale: Locale = .current) -> String {
            switch kind {
            case .overdue: "Overdue"
            case .day(let day): day.label(today: today, locale: locale)
            }
        }
    }

    /// The dated tasks in one list, in order. Decrufted ones aren't
    /// included; nor are tasks under a decrufted one.
    public static func tasks(in outline: Outline, list: URL) -> [ScheduledTask] {
        var result: [ScheduledTask] = []
        var ancestors: [TaskItem] = []
        for (i, item) in outline.items.enumerated() {
            if item.isHeading { ancestors = []; continue }
            ancestors = Array(ancestors.prefix(item.depth))
            defer { ancestors.append(item) }
            guard let due = item.due, item.state != .decrufted,
                  !ancestors.contains(where: { $0.state == .decrufted })
            else { continue }
            result.append(ScheduledTask(
                list: list, index: i, title: item.title, state: item.state, due: due,
                parents: ancestors.map(\.title)))
        }
        return result
    }

    /// Groups the tasks to show, by day: overdue first (oldest first),
    /// then today and each day after. Within a day, tasks keep the order
    /// they were given in (list by list).
    public static func groups(_ tasks: [ScheduledTask], today: DueDate) -> [Group] {
        let shown = tasks.filter { !$0.isDone || $0.due >= today }
        let overdue = shown.filter { $0.due < today }.enumerated()
            .sorted { ($0.element.due, $0.offset) < ($1.element.due, $1.offset) }.map(\.element)
        var groups: [Group] = overdue.isEmpty ? [] : [Group(kind: .overdue, tasks: overdue)]
        let upcoming = Dictionary(grouping: shown.filter { $0.due >= today }, by: \.due)
        for day in upcoming.keys.sorted() {
            groups.append(Group(kind: .day(day), tasks: upcoming[day]!))
        }
        return groups
    }

    /// How many open tasks are due today or overdue, for a badge.
    public static func dueCount(_ tasks: [ScheduledTask], today: DueDate) -> Int {
        tasks.filter { !$0.isDone && $0.due <= today }.count
    }

    /// Finds the task in `outline` (re-read since it was found): at its old
    /// index if that's still it, else the nearest with the same title and date.
    public static func locate(_ task: ScheduledTask, in outline: Outline) -> Int? {
        func matches(_ i: Int) -> Bool {
            let item = outline.items[i]
            return !item.isHeading && item.title == task.title && item.due == task.due
        }
        if outline.items.indices.contains(task.index), matches(task.index) { return task.index }
        return outline.items.indices.filter(matches).min { abs($0 - task.index) < abs($1 - task.index) }
    }

    /// Reads each list and gathers its dated tasks. Lists that can't be
    /// read (not downloaded yet, say) are skipped.
    public static func scan(_ lists: [URL]) -> [ScheduledTask] {
        lists.flatMap { url -> [ScheduledTask] in
            guard let text = try? MarkdownFileStore(fileURL: url).readText() else { return [] }
            return tasks(in: MarkdownCodec.decode(text), list: url)
        }
    }

    /// Marks the task done or open in its list's file. Returns false if it
    /// can't be found there any more.
    @discardableResult
    public static func setDone(_ done: Bool, _ task: ScheduledTask) throws -> Bool {
        try update(task) { outline, i in outline.setDone(done, at: [i]) }
    }

    /// Changes (or with nil, clears) the task's due date in its list's file.
    @discardableResult
    public static func setDue(_ due: DueDate?, _ task: ScheduledTask) throws -> Bool {
        try update(task) { outline, i in outline.setDue(due, at: i) }
    }

    private static func update(_ task: ScheduledTask, _ change: (inout Outline, Int) -> Void) throws -> Bool {
        let store = MarkdownFileStore(fileURL: task.list)
        guard let text = try store.readText() else { return false }
        var outline = MarkdownCodec.decode(text)
        guard let i = locate(task, in: outline) else { return false }
        change(&outline, i)
        let updated = MarkdownCodec.encode(outline)
        if updated != text { try store.writeText(updated) }
        return true
    }
}
