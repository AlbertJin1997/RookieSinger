import Foundation

enum TaskStatus: Hashable {
    case done, active, todo
}

struct TaskItem: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let duration: String
    let status: TaskStatus
    let iconSymbol: String
}
