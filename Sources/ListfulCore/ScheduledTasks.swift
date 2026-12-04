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
    public var state: TaskState
    /// The day it's shown under: its own date, or for a subtask of a
    /// dated task (`isDated` false), that task's.
    public var due: DueDate
    /// The titles of the tasks it's under, outermost first, for context.
    public let parents: [String]
    /// Whether the date is the task's own. Subtasks of a dated task are
    /// shown under it, but aren't dated themselves.
    public var isDated: Bool
    /// How far below the dated task it's under it is (0 for that task).
    public var depth: Int
    /// The index of the dated task it's shown under (its own, if dated).
    public var datedIndex: Int

    public var id: String { "\(list.path)#\(index)" }
    public var isDone: Bool { state != .open }

    public init(
        list: URL, index: Int, title: String, state: TaskState, due: DueDate, parents: [String] = [],
        isDated: Bool = true, depth: Int = 0, datedIndex: Int? = nil
    ) {
        self.list = list
        self.index = index
        self.title = title
        self.state = state
        self.due = due
        self.parents = parents
        self.isDated = isDated
        self.depth = depth
        self.datedIndex = datedIndex ?? index
    }
}

/// The Scheduled smart list: every task with a due date across the lists,
/// grouped by day. Open tasks show whenever they're due; done ones only
/// from today on, so a task ticked off today stays (ticked) until tomorrow,
/// and overdue ones that are done drop away. A dated task's subtasks come
/// with it, straight after it, whatever their state.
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

    /// The dated tasks in one list, in order, each followed by its
    /// subtasks (undated; a subtask with its own date starts its own run).
    /// Decrufted ones aren't included; nor are tasks under a decrufted one.
    public static func tasks(in outline: Outline, list: URL) -> [ScheduledTask] {
        var result: [ScheduledTask] = []
        var ancestors: [TaskItem] = []
        var dated: [(index: Int, depth: Int, due: DueDate)] = []  // the dated tasks we're under, innermost last
        for (i, item) in outline.items.enumerated() {
            if item.isHeading { ancestors = []; dated = []; continue }
            ancestors = Array(ancestors.prefix(item.depth))
            while let last = dated.last, last.depth >= item.depth { dated.removeLast() }
            defer { ancestors.append(item) }
            guard item.state != .decrufted, !ancestors.contains(where: { $0.state == .decrufted })
            else { continue }
            if let due = item.due {
                dated.append((i, item.depth, due))
                result.append(ScheduledTask(
                    list: list, index: i, title: item.title, state: item.state, due: due,
                    parents: ancestors.map(\.title)))
            } else if let under = dated.last {
                result.append(ScheduledTask(
                    list: list, index: i, title: item.title, state: item.state, due: under.due,
                    parents: ancestors.map(\.title), isDated: false, depth: item.depth - under.depth, datedIndex: under.index))
            }
        }
        return result
    }

    /// Groups the tasks to show, by day: overdue first (oldest first),
    /// then today and each day after. Within a day, tasks keep the order
    /// they were given in (list by list).
    public static func groups(_ tasks: [ScheduledTask], today: DueDate) -> [Group] {
        // Subtasks show when the dated task they're under does.
        let hidden = Set(tasks.filter { $0.depth == 0 && $0.isDone && $0.due < today }.map(\.id))
        let shown = tasks.filter { !hidden.contains("\($0.list.path)#\($0.datedIndex)") }
        let overdue = shown.filter { $0.due < today }.enumerated()
            .sorted { ($0.element.due, $0.offset) < ($1.element.due, $1.offset) }.map(\.element)
        var groups: [Group] = overdue.isEmpty ? [] : [Group(kind: .overdue, tasks: overdue)]
        let upcoming = Dictionary(grouping: shown.filter { $0.due >= today }, by: \.due)
        for day in upcoming.keys.sorted() {
            groups.append(Group(kind: .day(day), tasks: upcoming[day]!))
        }
        return groups
    }

    /// How many open dated tasks are due today or overdue, for a badge.
    public static func dueCount(_ tasks: [ScheduledTask], today: DueDate) -> Int {
        tasks.filter { $0.depth == 0 && !$0.isDone && $0.due <= today }.count
    }

    /// The tasks with `task` given another date (or none), as they'll be
    /// once re-read: its subtasks move with it, and taking a dated task's
    /// date away takes them away too. For showing a change straight away.
    public static func changingDue(
        _ tasks: [ScheduledTask], of task: ScheduledTask, to due: DueDate?
    ) -> [ScheduledTask] {
        guard let i = tasks.firstIndex(of: task) else { return tasks }
        var end = i + 1
        while end < tasks.count, tasks[end].list == task.list, tasks[end].depth > task.depth {
            end += 1
        }
        var result = tasks
        guard let due else {
            if task.isDated { result.removeSubrange(i..<end) }
            return result
        }
        for j in i..<end {
            result[j].due = due
            result[j].depth -= task.depth
            result[j].datedIndex = task.index
        }
        result[i].isDated = true
        return result
    }

    /// Finds the task in `outline` (re-read since it was found): at its old
    /// index if that's still it, else the nearest with the same title and date.
    public static func locate(_ task: ScheduledTask, in outline: Outline) -> Int? {
        func matches(_ i: Int) -> Bool {
            let item = outline.items[i]
            return !item.isHeading && item.title == task.title && item.due == (task.isDated ? task.due : nil)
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
