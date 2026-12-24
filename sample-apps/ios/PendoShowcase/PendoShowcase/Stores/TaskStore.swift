import Combine
import Foundation

@MainActor
final class TaskStore: ObservableObject {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "All", today = "Today", upcoming = "Upcoming", overdue = "Overdue", completed = "Done"
        var id: String { rawValue }
    }

    enum Sort: String, CaseIterable, Identifiable {
        case dueDate = "Due date", priority = "Priority", created = "Newest"
        var id: String { rawValue }
    }

    @Published private(set) var tasks: [TaskItem] { didSet { Persistence.save(tasks, to: "tasks.json") } }
    @Published private(set) var focusMinutesToday: Int {
        didSet { UserDefaults.standard.set(focusMinutesToday, forKey: focusKey) }
    }

    private let pendo: PendoService
    private var focusKey: String { "tasks.focusMinutes." + Self.dayStamp() }

    init(pendo: PendoService? = nil) {
        self.pendo = pendo ?? .shared
        tasks = Persistence.load([TaskItem].self, from: "tasks.json") ?? SampleData.starterTasks
        focusMinutesToday = UserDefaults.standard.integer(forKey: "tasks.focusMinutes." + Self.dayStamp())
    }

    // MARK: Queries

    func tasks(filter: Filter, category: TaskItem.Category?, search: String, sort: Sort) -> [TaskItem] {
        var result = tasks.filter { task in
            switch filter {
            case .all: return !task.isCompleted
            case .today: return !task.isCompleted && (task.isDueToday || task.isOverdue)
            case .upcoming: return !task.isCompleted && (task.dueDate.map { $0 > Date() && !task.isDueToday } ?? false)
            case .overdue: return task.isOverdue
            case .completed: return task.isCompleted
            }
        }
        if let category { result = result.filter { $0.category == category } }
        let query = search.trimmingCharacters(in: .whitespaces)
        if !query.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.notes.localizedCaseInsensitiveContains(query) }
        }
        switch sort {
        case .dueDate:
            result.sort { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
        case .priority:
            result.sort { $0.priority > $1.priority }
        case .created:
            result.sort { $0.createdAt > $1.createdAt }
        }
        return result
    }

    var openCount: Int { tasks.filter { !$0.isCompleted }.count }
    var dueTodayCount: Int { tasks.filter { !$0.isCompleted && ($0.isDueToday || $0.isOverdue) }.count }
    var completedTodayCount: Int {
        tasks.filter { $0.completedAt.map(Calendar.current.isDateInToday) ?? false }.count
    }
    var completionRate: Double {
        tasks.isEmpty ? 0 : Double(tasks.filter(\.isCompleted).count) / Double(tasks.count)
    }

    struct DayCount: Identifiable {
        let day: Date
        let count: Int
        var id: Date { day }
    }

    /// Completed-task counts for the last 7 days (oldest first), for the Home chart.
    var weeklyCompletions: [DayCount] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let count = tasks.filter { $0.completedAt.map { cal.isDate($0, inSameDayAs: day) } ?? false }.count
            return DayCount(day: day, count: count)
        }
    }

    // MARK: Mutations

    func add(_ task: TaskItem) {
        tasks.insert(task, at: 0)
        pendo.track(.taskCreated(task))
    }

    func update(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        let wasCompleted = tasks[index].isCompleted
        tasks[index] = task
        if !wasCompleted && task.isCompleted { pendo.track(.taskCompleted(task)) }
    }

    func toggle(_ task: TaskItem) {
        var updated = task
        updated.isCompleted.toggle()
        updated.completedAt = updated.isCompleted ? Date() : nil
        update(updated)
    }

    func toggleSubtask(_ subtask: TaskItem.Subtask, in task: TaskItem) {
        var updated = task
        guard let index = updated.subtasks.firstIndex(where: { $0.id == subtask.id }) else { return }
        updated.subtasks[index].isDone.toggle()
        update(updated)
    }

    func delete(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        pendo.track(.taskDeleted(priority: task.priority.rawValue))
    }

    func clearCompleted() {
        tasks.removeAll(where: \.isCompleted)
    }

    func recordFocusSession(minutes: Int) {
        focusMinutesToday += minutes
        pendo.track(.focusSessionFinished(minutes: minutes))
    }

    func reset() {
        tasks = SampleData.starterTasks
        focusMinutesToday = 0
    }

    private static func dayStamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
