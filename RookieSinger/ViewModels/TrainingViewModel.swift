import Foundation
import SwiftUI
import Observation

/// 训练 Tab 的 ViewModel。
/// 数据全部来自 MockDataService；视图层只读 vm 的属性 + 调用 vm 的方法。
@Observable
final class TrainingViewModel {
    var userName: String = "张小羽"
    var greeting: String = TrainingViewModel.makeGreeting()
    var estimatedMinutes: Int = 15
    var completedCount: Int = 1
    var totalCount: Int = 3

    let tasks: [TaskItem] = MockDataService.tasks
    let quickStarts: [QuickStart] = [
        QuickStart(title: "自由练歌", subtitle: "从曲库随选", symbol: "music.note",
                   gradColors: [Color(red: 232/255, green: 84/255, blue: 29/255),
                                Color(red: 255/255, green: 124/255, blue: 69/255)]),
        QuickStart(title: "继续上次", subtitle: "平凡之路", symbol: "arrow.counterclockwise",
                   gradColors: [Color(red: 10/255,  green: 191/255, blue: 163/255),
                                Color(red: 6/255,   green: 182/255, blue: 212/255)]),
    ]

    var progressFraction: Double {
        Double(completedCount) / Double(max(totalCount, 1))
    }

    var remainingHint: String {
        let left = max(totalCount - completedCount, 0)
        return "再完成 \(left) 项达成今日目标"
    }

    private static func makeGreeting() -> String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<11:  return "早上好 👋"
        case 11..<14: return "中午好 👋"
        case 14..<18: return "下午好 👋"
        default:      return "晚上好 👋"
        }
    }
}

struct QuickStart: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let gradColors: [Color]
}
