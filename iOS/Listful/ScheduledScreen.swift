import SwiftUI
import ListfulCore

/// The Scheduled smart list: every task with a date, from all the lists,
/// under a heading for each day (overdue ones first). Tap the circle to
/// tick one off; tap the task to open its list there.
struct ScheduledScreen: View {
    @Bindable var library: LibraryStore
    @State private var picking: ScheduledTask?

    var body: some View {
        let groups = ScheduledTasks.groups(library.scheduledTasks, today: library.today)
        Group {
            if groups.isEmpty {
                ContentUnavailableView(
                    "Nothing Scheduled", systemImage: "calendar",
                    description: Text("Give a task a date (long-press it, or the calendar button above the keyboard), and it shows here, whichever list it's in."))
            } else {
                List {
                    ForEach(groups) { group in
                        Section {
                            ForEach(group.tasks) { task in
                                row(task, showsDate: group.kind == .overdue && task.depth == 0)
                            }
                        } header: {
                            Text(group.title(today: library.today))
                                .foregroundStyle(group.kind == .overdue ? Color.red : Color.primary)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Scheduled")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { library.refresh() }
        .sheet(item: $picking) { task in
            DueSheet(due: task.isDated ? task.due : nil) { library.setDue($0, task) }
        }
    }

    private func row(_ task: ScheduledTask, showsDate: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Button { library.setDone(!task.isDone, task) } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .imageScale(.large)
                    .foregroundStyle(task.isDone ? Color.accentColor : Color.secondary)
                    .contentShape(Rectangle().inset(by: -8))
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(task.isDone ? "Mark open" : "Mark done")

            Button { library.show(task) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title.isEmpty ? "Untitled" : task.title)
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

            if showsDate {
                Text(task.due.label(today: library.today))
                    .font(.subheadline)
                    .foregroundStyle(.red)
            }
        }
        .padding(.leading, CGFloat(task.depth) * 24)
        .swipeActions(edge: .leading) {
            Button(task.isDone ? "Open" : "Done", systemImage: "checkmark") { library.setDone(!task.isDone, task) }
                .tint(.green)
        }
        .swipeActions(edge: .trailing) {
            Button("Date", systemImage: "calendar") { picking = task }
                .tint(.blue)
        }
        .contextMenu {
            Button("Show in List", systemImage: "list.bullet") { library.show(task) }
            Button(task.isDated ? "Change Date…" : "Set Date…", systemImage: "calendar") { picking = task }
            if task.isDated {
                Button("Remove Date", systemImage: "calendar.badge.minus", role: .destructive) { library.setDue(nil, task) }
            }
        }
    }
}

/// A task's date beside it: "Today", "Fri 11 Dec" and so on, red once it's
/// overdue.
struct DueChip: View {
    let due: DueDate
    let isDone: Bool

    var body: some View {
        let today = DueDate.today()
        Label(due.label(today: today), systemImage: "calendar")
            .font(.footnote)
            .foregroundStyle(!isDone && due < today ? Color.red : due == today && !isDone ? Color.accentColor : Color.secondary)
            .labelStyle(.titleAndIcon)
            .fixedSize()
    }
}

/// Picks a task's date: quick choices, a calendar, and Remove Date.
struct DueSheet: View {
    let due: DueDate?
    let choose: (DueDate?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()

    var body: some View {
        let today = DueDate.today()
        NavigationStack {
            Form {
                Section {
                    Button("Today") { pick(today) }
                    Button("Tomorrow") { pick(today.adding(days: 1)) }
                    Button("Next Week") { pick(today.adding(days: 7)) }
                }
                Section {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                if due != nil {
                    Section {
                        Button("Remove Date", role: .destructive) { pick(nil) }
                    }
                }
            }
            .navigationTitle("Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Set") { pick(DueDate(date)) } }
            }
        }
        .presentationDetents([.large])
        .onAppear { date = (due ?? today).date() }
    }

    private func pick(_ due: DueDate?) {
        choose(due)
        dismiss()
    }
}
