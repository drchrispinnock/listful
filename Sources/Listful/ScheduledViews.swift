import SwiftUI
import ListfulCore

/// The Scheduled smart list: every task with a date, from all the lists,
/// under a heading for each day (overdue ones first). Ticking one off
/// changes its list; clicking it opens the list there.
struct ScheduledView: View {
    let library: LibraryModel

    var body: some View {
        let groups = ScheduledTasks.groups(library.scheduledTasks, today: library.today)
        Group {
            if groups.isEmpty {
                ContentUnavailableView {
                    Label("Nothing Scheduled", systemImage: "calendar")
                } description: {
                    Text("Give a task a date with Task › Set Date… (⇧⌘T), and it shows here, whichever list it's in.")
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(groups) { group in
                            Text(group.title(today: library.today))
                                .font(.title3.bold())
                                .foregroundStyle(group.kind == .overdue ? Color.red : Color.primary)
                                .padding(.top, group == groups.first ? 0 : 14)
                                .padding(.bottom, 2)
                            ForEach(group.tasks) { task in
                                ScheduledRow(library: library, task: task, showsDate: group.kind == .overdue && task.depth == 0)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(Color(nsColor: .textBackgroundColor))
            }
        }
        .navigationTitle("Scheduled")
    }
}

struct ScheduledRow: View {
    let library: LibraryModel
    let task: ScheduledTask
    let showsDate: Bool
    @AppStorage(DisplaySettings.showStrikethrough) private var showStrikethrough = true

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Button {
                library.setDone(!task.isDone, task)
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isDone ? Color.accentColor : Color.secondary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(task.isDone ? "Mark open" : "Mark done")
            .accessibilityLabel(task.isDone ? "Mark open" : "Mark done")

            Button {
                library.show(task)
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text(Links.attributed(task.title.isEmpty ? "Untitled" : task.title))
                        .strikethrough(task.isDone && showStrikethrough)
                        .foregroundStyle(task.isDone ? .secondary : .primary)
                    if task.depth == 0 {
                        Text(([library.displayName(of: task.list)] + task.parents).joined(separator: " › "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Show in “\(library.displayName(of: task.list))”")

            if showsDate {
                Text(task.due.label(today: library.today))
                    .font(.callout)
                    .foregroundStyle(.red)
            }
        }
        .padding(.vertical, 3)
        .padding(.leading, CGFloat(task.depth) * 22)
        .contextMenu {
            Button("Show in List") { library.show(task) }
            Divider()
            Button("Today") { library.setDue(library.today, task) }
            Button("Tomorrow") { library.setDue(library.today.adding(days: 1), task) }
            Button("Next Week") { library.setDue(library.today.adding(days: 7), task) }
            if task.isDated {
                Divider()
                Button("Remove Date") { library.setDue(nil, task) }
            }
        }
    }
}

/// A task's date beside it in a list: "Today", "Fri 11 Dec" and so on,
/// red once it's overdue. Click it to change the date.
struct DueChip: View {
    let due: DueDate
    let isDone: Bool
    let action: () -> Void

    var body: some View {
        let today = DueDate.today()
        let isOverdue = !isDone && due < today
        Button(action: action) {
            Label(due.label(today: today), systemImage: "calendar")
                .font(.callout)
                .foregroundStyle(isOverdue ? Color.red : due == today && !isDone ? Color.accentColor : Color.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .background(Capsule().fill(Color.secondary.opacity(0.12)))
                .fixedSize()
        }
        .buttonStyle(.plain)
        .help("Due \(due.date().formatted(date: .complete, time: .omitted)); click to change")
    }
}

/// Picks a task's date: quick choices, a calendar, and Remove Date.
struct DuePicker: View {
    let due: DueDate?
    let choose: (DueDate?) -> Void

    var body: some View {
        let today = DueDate.today()
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button("Today") { choose(today) }
                Button("Tomorrow") { choose(today.adding(days: 1)) }
                Button("Next Week") { choose(today.adding(days: 7)) }
            }
            DatePicker(
                "Date",
                selection: Binding(
                    get: { (due ?? today).date() },
                    set: { choose(DueDate($0)) }),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            if due != nil {
                Button("Remove Date", role: .destructive) { choose(nil) }
            }
        }
        .padding(12)
    }
}
