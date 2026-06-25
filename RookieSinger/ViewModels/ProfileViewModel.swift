import Foundation
import Observation
import SwiftUI

/// "我的" Tab ViewModel：用户信息 + 设置菜单
@Observable
final class ProfileViewModel {
    var userName: String = "张小羽"
    var avatarInitial: String { String(userName.prefix(1)) }
    var level: Int = 4
    var levelTitle: String = "进阶练习生"
    var vocalRange: String = "A3 - E5"
    var totalDays: Int = 42
    var totalMinutes: Int = 1280

    /// 下一等级进度（mock 0.62）
    var nextLevelProgress: Double = 0.62

    var menuItems: [ProfileMenuItem] = [
        ProfileMenuItem(symbol: "chart.line.uptrend.xyaxis",
                        title: "我的音准趋势",
                        subtitle: "查看近 30 天详细数据"),
        ProfileMenuItem(symbol: "trophy.fill",
                        title: "我的成就",
                        subtitle: "已解锁 3 / 6"),
        ProfileMenuItem(symbol: "square.and.arrow.down",
                        title: "下载录音",
                        subtitle: "保存到本地"),
        ProfileMenuItem(symbol: "heart.fill",
                        title: "收藏曲库",
                        subtitle: "12 首"),
        ProfileMenuItem(symbol: "gearshape.fill",
                        title: "设置",
                        subtitle: "音高校准 / 通知 / 隐私"),
    ]

    var stats: [ProfileStat] {
        [
            ProfileStat(value: "\(totalDays)",    label: "累计打卡"),
            ProfileStat(value: "\(totalMinutes)", label: "总练习分钟"),
            ProfileStat(value: "\(level)",        label: "当前等级"),
        ]
    }
}

struct ProfileMenuItem: Identifiable, Hashable {
    let id = UUID()
    let symbol: String
    let title: String
    let subtitle: String
}

struct ProfileStat: Identifiable, Hashable {
    let id = UUID()
    let value: String
    let label: String
}
