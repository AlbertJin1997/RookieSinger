import Foundation
import SwiftUI

/// 内存中的示例数据服务。
/// MVVM 划分：Service 是 Model 层的"数据源"，被 ViewModel 注入使用。
/// 后续要替换为真实后端 / 本地持久化时，只改这一个文件。
enum MockDataService {
    // 6 首示例歌（与 Figma Make 一致）
    static let songs: [Song] = [
        Song(id: 1, title: "平凡之路",  artist: "朴树",   difficulty: .newbie,
             duration: "4:32", bpm: 88,  bestScore: 86,
             gradColors: [Color(red: 232/255, green: 84/255, blue: 29/255),
                          Color(red: 255/255, green: 124/255, blue: 69/255)]),
        Song(id: 2, title: "晴天",      artist: "周杰伦", difficulty: .intermediate,
             duration: "4:31", bpm: 96,  bestScore: 79,
             gradColors: [Color(red: 10/255,  green: 191/255, blue: 163/255),
                          Color(red: 14/255,  green: 165/255, blue: 233/255)]),
        Song(id: 3, title: "那女孩对我说", artist: "Bii", difficulty: .newbie,
             duration: "3:45", bpm: 82,  bestScore: 91,
             gradColors: [Color(red: 244/255, green: 63/255,  blue: 94/255),
                          Color(red: 251/255, green: 146/255, blue: 60/255)]),
        Song(id: 4, title: "成都",      artist: "赵雷",   difficulty: .newbie,
             duration: "5:22", bpm: 72,  bestScore: 88,
             gradColors: [Color(red: 217/255, green: 119/255, blue: 6/255),
                          Color(red: 245/255, green: 158/255, blue: 11/255)]),
        Song(id: 5, title: "夜曲",      artist: "周杰伦", difficulty: .intermediate,
             duration: "4:08", bpm: 100, bestScore: nil,
             gradColors: [Color(red: 15/255,  green: 118/255, blue: 110/255),
                          Color(red: 10/255,  green: 191/255, blue: 163/255)]),
        Song(id: 6, title: "童话",      artist: "光良",   difficulty: .newbie,
             duration: "4:23", bpm: 76,  bestScore: 74,
             gradColors: [Color(red: 2/255,   green: 132/255, blue: 199/255),
                          Color(red: 56/255,  green: 189/255, blue: 248/255)]),
    ]

    // 3 个训练任务
    static let tasks: [TaskItem] = [
        TaskItem(id: 1, title: "半音阶上行",     subtitle: "C 大调 · 音阶练习",
                 duration: "约3分钟", status: .done,   iconSymbol: "music.note"),
        TaskItem(id: 2, title: "跟唱 · 平凡之路", subtitle: "朴树 · 新手难度",
                 duration: "约5分钟", status: .active, iconSymbol: "mic.fill"),
        TaskItem(id: 3, title: "持续音训练",     subtitle: "A4 · 维持 15 秒",
                 duration: "约2分钟", status: .todo,   iconSymbol: "waveform"),
    ]

    // 4 个工具 + 节拍器
    static let tools: [ToolItem] = [
        ToolItem(id: "scale",    name: "音阶练习",   desc: "训练音准基础，多种调式",
                 time: "约5分钟", symbol: "music.note",
                 gradColors: [Color(red: 232/255, green: 84/255, blue: 29/255),
                              Color(red: 255/255, green: 124/255, blue: 69/255)]),
        ToolItem(id: "longtone", name: "持续音",     desc: "稳定音高，锻炼气息控制",
                 time: "约3分钟", symbol: "waveform",
                 gradColors: [Color(red: 10/255, green: 191/255, blue: 163/255),
                              Color(red: 14/255, green: 165/255, blue: 233/255)]),
        ToolItem(id: "interval", name: "音程跟唱",   desc: "二度到八度，逐步提升",
                 time: "约4分钟", symbol: "bolt.fill",
                 gradColors: [Color(red: 245/255, green: 158/255, blue: 11/255),
                              Color(red: 239/255, green: 68/255,  blue: 68/255)]),
        ToolItem(id: "vowel",    name: "元音稳定度", desc: "共振腔训练，提升音色",
                 time: "约3分钟", symbol: "mic.fill",
                 gradColors: [Color(red: 244/255, green: 63/255, blue: 94/255),
                              Color(red: 251/255, green: 146/255, blue: 60/255)]),
    ]

    // 6 个成就徽章
    static let achievements: [Achievement] = [
        Achievement(id: 1, name: "点火！",   desc: "连续打卡7天",   emoji: "🔥", unlocked: true),
        Achievement(id: 2, name: "首次满分", desc: "单句得100分",   emoji: "🎯", unlocked: true),
        Achievement(id: 3, name: "十首入门", desc: "完成10首跟唱", emoji: "🎵", unlocked: true),
        Achievement(id: 4, name: "音域突破", desc: "音域超过2个八度", emoji: "🌟", unlocked: false),
        Achievement(id: 5, name: "月度坚持", desc: "连续打卡30天", emoji: "⚡", unlocked: false),
        Achievement(id: 6, name: "音准大师", desc: "平均分超过90分", emoji: "🏆", unlocked: false),
    ]

    // 7 天音准趋势
    static let trend: [TrendPoint] = [
        TrendPoint(id: 0, day: "周一", score: 72),
        TrendPoint(id: 1, day: "周二", score: 75),
        TrendPoint(id: 2, day: "周三", score: 71),
        TrendPoint(id: 3, day: "周四", score: 78),
        TrendPoint(id: 4, day: "周五", score: 82),
        TrendPoint(id: 5, day: "周六", score: 80),
        TrendPoint(id: 6, day: "今天", score: 86),
    ]

    // 4 句分句成绩
    static let phraseScores: [PhraseScore] = [
        PhraseScore(id: 0, text: "主歌第一句", score: 88, note: "音准稳定"),
        PhraseScore(id: 1, text: "主歌第二句", score: 76, note: "稍偏低，注意气息"),
        PhraseScore(id: 2, text: "副歌一",     score: 92, note: "表现出色 ✨"),
        PhraseScore(id: 3, text: "副歌二",     score: 84, note: "继续保持"),
    ]

    // 跟唱页歌词（平凡之路）
    static let lyrics: [LyricLine] = [
        LyricLine(id: 0, text: "我曾经跨过山和大海", isActive: false),
        LyricLine(id: 1, text: "也穿过人山人海",     isActive: true),
        LyricLine(id: 2, text: "我曾经拥有着一切",   isActive: false),
    ]
}

/// 歌词单行
struct LyricLine: Identifiable, Hashable {
    let id: Int
    let text: String
    let isActive: Bool
}
