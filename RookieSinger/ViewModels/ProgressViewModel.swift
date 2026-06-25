import Foundation
import Observation
import SwiftUI

/// 进度 Tab 的 ViewModel：连续打卡、今日时长、7 天趋势、成就列表、综合统计。
@Observable
final class ProgressViewModel {
    var userName: String = "张小羽"
    var streakDays: Int = 7
    var todayMinutes: Int = 18
    var weeklyMinutes: Int = 142
    var totalSongs: Int = 23
    var averageScore: Int = 84

    let trend: [TrendPoint] = MockDataService.trend
    let achievements: [Achievement] = MockDataService.achievements

    var greetingSubtitle: String {
        "已连续打卡 \(streakDays) 天，继续保持"
    }

    var stats: [ProgressStat] {
        [
            ProgressStat(title: "今日练习", value: "\(todayMinutes)",  unit: "分钟",
                         gradColors: [Theme.Color.primary, Theme.Color.primary2],
                         symbol: "clock.fill"),
            ProgressStat(title: "本周练习", value: "\(weeklyMinutes)", unit: "分钟",
                         gradColors: [Theme.Color.accent,
                                      Color(red: 14/255,  green: 165/255, blue: 233/255)],
                         symbol: "calendar"),
            ProgressStat(title: "跟唱曲目", value: "\(totalSongs)",    unit: "首",
                         gradColors: [Theme.Color.warn,
                                      Theme.Color.error],
                         symbol: "music.note.list"),
        ]
    }

    /// 趋势图用的最高分，用于 Charts 量程
    var trendMaxScore: Int {
        max((trend.map { $0.score }.max() ?? 100) + 8, 100)
    }
}

struct ProgressStat: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let value: String
    let unit: String
    let gradColors: [Color]
    let symbol: String
}
