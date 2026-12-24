import Foundation

struct TaskItem: Identifiable, Codable, Hashable {
    enum Priority: String, Codable, CaseIterable, Identifiable, Comparable {
        case low = "Low", medium = "Medium", high = "High", urgent = "Urgent"
        var id: String { rawValue }

        private var rank: Int {
            switch self {
            case .low: return 0
            case .medium: return 1
            case .high: return 2
            case .urgent: return 3
            }
        }

        static func < (lhs: Priority, rhs: Priority) -> Bool { lhs.rank < rhs.rank }
    }

    enum Category: String, Codable, CaseIterable, Identifiable {
        case work = "Work", personal = "Personal", learning = "Learning", health = "Health"
        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .work: return "briefcase"
            case .personal: return "house"
            case .learning: return "book"
            case .health: return "heart"
            }
        }
    }

    var id = UUID()
    var title: String
    var notes: String = ""
    var priority: Priority = .medium
    var category: Category = .work
    var dueDate: Date?
    var isCompleted = false
    var completedAt: Date?
    var createdAt = Date()
    var subtasks: [Subtask] = []

    struct Subtask: Identifiable, Codable, Hashable {
        var id = UUID()
        var title: String
        var isDone = false
    }

    var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < Calendar.current.startOfDay(for: Date())
    }

    var isDueToday: Bool {
        guard let dueDate else { return false }
        return Calendar.current.isDateInToday(dueDate)
    }
}
