import Foundation

enum AppTab: String, CaseIterable, Identifiable, Hashable {
    case training, library, tools, progress, profile
    var id: String { rawValue }
    var label: String {
        switch self {
        case .training: "训练"
        case .library:  "曲库"
        case .tools:    "工具"
        case .progress: "进度"
        case .profile:  "我的"
        }
    }
    var symbol: String {
        switch self {
        case .training: "target"
        case .library:  "music.note"
        case .tools:    "wrench.and.screwdriver"
        case .progress: "chart.bar.fill"
        case .profile:  "person.crop.circle"
        }
    }
}
