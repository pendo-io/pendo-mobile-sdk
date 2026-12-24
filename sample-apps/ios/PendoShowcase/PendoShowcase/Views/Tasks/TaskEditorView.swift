import SwiftUI
import Pendo

struct TaskEditorView: View {
    @EnvironmentObject private var store: TaskStore
    @Environment(\.dismiss) private var dismiss

    private let isNew: Bool
    @State private var draft: TaskItem
    @State private var hasDueDate: Bool
    @State private var newSubtask = ""
    @State private var confirmDelete = false

    init(task: TaskItem?) {
        isNew = task == nil
        let initial = task ?? TaskItem(title: "")
        _draft = State(initialValue: initial)
        _hasDueDate = State(initialValue: initial.dueDate != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What needs to be done?", text: $draft.title, axis: .vertical)
                        .font(.headline)
                    TextField("Notes", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Details") {
                    Picker("Priority", selection: $draft.priority) {
                        ForEach(TaskItem.Priority.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pendoTag("task-editor-priority")
                    Picker("Category", selection: $draft.category) {
                        ForEach(TaskItem.Category.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag($0) }
                    }
                    .pendoTag("task-editor-category")
                    Toggle("Due date", isOn: $hasDueDate.animation())
                        .pendoTag("task-editor-due-toggle")
                    if hasDueDate {
                        DatePicker("Due", selection: Binding(
                            get: { draft.dueDate ?? Date() },
                            set: { draft.dueDate = $0 }
                        ), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                    }
                }

                Section("Subtasks") {
                    ForEach($draft.subtasks) { $subtask in
                        HStack {
                            Button { subtask.isDone.toggle() } label: {
                                Image(systemName: subtask.isDone ? "checkmark.square.fill" : "square")
                            }
                            .buttonStyle(.borderless)
                            TextField("Subtask", text: $subtask.title)
                        }
                    }
                    .onDelete { draft.subtasks.remove(atOffsets: $0) }
                    HStack {
                        TextField("Add subtask", text: $newSubtask)
                            .onSubmit(addSubtask)
                        Button(action: addSubtask) { Image(systemName: "plus.circle.fill") }
                            .disabled(newSubtask.trimmingCharacters(in: .whitespaces).isEmpty)
                            .pendoTag("task-editor-add-subtask")
                    }
                }

                if !isNew {
                    Section {
                        Toggle("Completed", isOn: $draft.isCompleted)
                        Button("Delete task", role: .destructive) { confirmDelete = true }
                            .pendoTag("task-editor-delete")
                    }
                }
            }
            .navigationTitle(isNew ? "New task" : "Edit task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "Add" : "Save", action: save)
                        .fontWeight(.semibold)
                        .disabled(draft.title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .pendoTag("task-editor-save")
                }
            }
            .confirmationDialog("Delete this task?", isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    store.delete(draft)
                    dismiss()
                }
            }
            .trackPage(pageId: isNew ? "task-create" : "task-edit")
        }
    }

    private func addSubtask() {
        let title = newSubtask.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        draft.subtasks.append(.init(title: title))
        newSubtask = ""
    }

    private func save() {
        var task = draft
        task.title = task.title.trimmingCharacters(in: .whitespaces)
        if !hasDueDate { task.dueDate = nil } else if task.dueDate == nil { task.dueDate = Date() }
        if task.isCompleted && task.completedAt == nil { task.completedAt = Date() }
        if !task.isCompleted { task.completedAt = nil }
        if isNew { store.add(task) } else { store.update(task) }
        dismiss()
    }
}
