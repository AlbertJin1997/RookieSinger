import SwiftUI

/// 设计系统 token：颜色 / 字体 / 间距 / 圆角 / 阴影。
/// 直接对位 Figma Make 的 App.tsx + theme.css。
enum Theme {
    enum Color {
        // 品牌主色（暖橙）
        static let primary  = SwiftUI.Color(red: 232/255, green: 84/255,  blue: 29/255)  // #E8541D
        static let primary2 = SwiftUI.Color(red: 255/255, green: 124/255, blue: 69/255)  // #FF7C45

        // 状态色
        static let accent   = SwiftUI.Color(red: 10/255,  green: 191/255, blue: 163/255) // #0ABFA3
        static let warn     = SwiftUI.Color(red: 255/255, green: 181/255, blue: 71/255)  // #FFB547
        static let error    = SwiftUI.Color(red: 255/255, green: 92/255,  blue: 122/255) // #FF5C7A

        // 中性色（暖灰系，对位设计稿 #FAF8F5 / #EDE9E3 / #78716C）
        static let bg       = SwiftUI.Color(red: 250/255, green: 248/255, blue: 245/255) // #FAF8F5
        static let card     = SwiftUI.Color.white
        static let text     = SwiftUI.Color(red: 26/255,  green: 18/255,  blue: 8/255)   // #1A1208
        static let sub      = SwiftUI.Color(red: 120/255, green: 113/255, blue: 108/255) // #78716C
        static let border   = SwiftUI.Color(red: 237/255, green: 233/255, blue: 227/255) // #EDE9E3
        static let muted    = SwiftUI.Color(red: 245/255, green: 242/255, blue: 238/255) // #F5F2EE

        // 演唱页深色背景
        static let singingBg = SwiftUI.Color(red: 19/255,  green: 13/255,  blue: 8/255)   // #130D08
    }

    /// 圆角 token（对位设计稿 --radius = 16 + --radius-sm/md/lg/xl）
    enum Radius {
        static let xl:     CGFloat = 28   // Hero 大卡（结果页）
        static let lg:     CGFloat = 24   // Hero 中卡（训练页）
        static let card:   CGFloat = 20   // 标准卡（曲库 / 工具 / 进度 / 我的）
        static let cardSm: CGFloat = 18   // 中卡（任务卡 / 进度 stat 卡）
        static let btnLg:  CGFloat = 16   // 大按钮（"再唱一遍"）
        static let btn:    CGFloat = 15   // 中按钮（"收藏/分享录音"）
        static let pill:   CGFloat = 22   // pill 形 chip（mode toggle item / endSinging 按钮）
        static let search: CGFloat = 14   // 搜索框
        static let chip:   CGFloat = 9    // 小 chip / 难度徽章
        static let badge:  CGFloat = 7    // 微角标
    }
}
