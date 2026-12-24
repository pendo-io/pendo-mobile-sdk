import SwiftUI
import Pendo

struct TasksView: View {
    @EnvironmentObject private var store: TaskStore
    @EnvironmentObject private var pendo: PendoService

    @State private var filter: TaskStore.Filter = .all
    @State private var category: TaskItem.Category?
    @State private var sort: TaskStore.Sort = .dueDate
    @State private var search = ""
    @State private var editing: TaskItem?
    @State private var showNewTask = false
    @State private var showFocus = false
    @State private var confirmClear = false

    private var visible: [TaskItem] { store.tasks(filter: filter, category: category, search: search, sort: sort) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    summary
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Picker("Filter", selection: $filter) {
                        ForEach(TaskStore.Filter.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .pendoTag("tasks-filter")
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                if visible.isEmpty {
                    EmptyStateView(symbol: filter == .completed ? "checkmark.circle" : "sparkles",
                                   title: filter == .completed ? "Nothing completed yet" : "All clear!",
                                   message: "Tap + to add a task.",
                                   actionTitle: "New task") { showNewTask = true }
                        .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(visible) { task in
                            TaskRow(task: task)
                                .contentShape(Rectangle())
                                .onTapGesture { editing = task }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.delete(task) } label: { Label("Delete", systemImage: "trash") }
                                }
                                .swipeActions(edge: .leading) {
                                    Button { store.toggle(task) } label: {
                                        Label(task.isCompleted ? "Reopen" : "Done", systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
                                    }
                                    .tint(.green)
                                }
                        }
                    } header: {
                        Text("\(visible.count) task\(visible.count == 1 ? "" : "s")")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Tasks")
            .searchable(text: $search, prompt: "Search tasks")
            .onSubmit(of: .search) {
                pendo.track(.searchPerformed(scope: "tasks", query: search, resultCount: visible.count))
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Picker("Sort by", selection: $sort) {
                            ForEach(TaskStore.Sort.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Category", selection: $category) {
                            Text("All categories").tag(TaskItem.Category?.none)
                            ForEach(TaskItem.Category.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag(Optional($0)) }
                        }
                        Divider()
                        Button("Clear completed", role: .destructive) { confirmClear = true }
                    } label: {
                        Image(systemName: category == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                    }
                    .accessibilityLabel("Sort and filter tasks")
                    .pendoTag("tasks-options-menu")
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button { showFocus = true } label: { Image(systemName: "timer") }
                        .accessibilityLabel("Focus timer")
                        .pendoTag("tasks-focus")
                    Button { showNewTask = true } label: { Image(systemName: "plus.circle.fill").font(.title3) }
                        .accessibilityLabel("New task")
                        .pendoTag("tasks-add")
                }
            }
            .sheet(isPresented: $showNewTask) { TaskEditorView(task: nil) }
            .sheet(item: $editing) { TaskEditorView(task: $0) }
            .fullScreenCover(isPresented: $showFocus) { FocusTimerView() }
            .confirmationDialog("Remove all completed tasks?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Clear completed", role: .destructive) { store.clearCompleted() }
            }
        }
    }

    private var summary: some View {
        HStack(spacing: 16) {
            Gauge(value: store.completionRate) {
                EmptyView()
            } currentValueLabel: {
                Text("\(Int(store.completionRate * 100))%").font(.caption.bold())
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(LinearGradient.brand)
            .scaleEffect(1.2)
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(store.openCount) open · \(store.dueTodayCount) due today").font(.headline)
                Text("\(store.completedTodayCount) completed today · \(store.focusMinutesToday) focus min")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .card()
    }
}

struct TaskRow: View {
    @EnvironmentObject private var store: TaskStore
    let task: TaskItem

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button { withAnimation { store.toggle(task) } } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? Color.green : priorityColor)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(task.isCompleted ? "Mark as not done" : "Mark as done")
            .pendoTag("task-toggle")

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                HStack(spacing: 8) {
                    Label(task.category.rawValue, systemImage: task.category.symbol)
                    if let due = task.dueDate {
                        Label(due.formatted(.dateTime.month(.abbreviated).day()), systemImage: "calendar")
                            .foregroundStyle(task.isOverdue ? .red : .secondary)
                    }
                    if !task.subtasks.isEmpty {
                        Label("\(task.subtasks.filter(\.isDone).count)/\(task.subtasks.count)", systemImage: "list.bullet")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            if task.priority >= .high && !task.isCompleted {
                Badge(text: task.priority.rawValue, color: priorityColor)
            }
        }
        .padding(.vertical, 4)
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low: return .gray
        case .medium: return .blue
        case .high: return .orange
        case .urgent: return .red
        }
    }
}
