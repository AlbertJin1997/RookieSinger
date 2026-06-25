import SwiftUI

/// 设计系统 token：颜色 / 字体 / 间距 / 阴影。
/// 直接对位 Figma Make 的 CSS theme.css 与 PRD 的颜色规范。
enum Theme {
    enum Color {
        // 品牌主色（暖橙）
        static let primary  = SwiftUI.Color(red: 232/255, green: 84/255,  blue: 29/255)  // #E8541D
        static let primary2 = SwiftUI.Color(red: 255/255, green: 124/255, blue: 69/255)  // #FF7C45

        // 状态色
        static let accent   = SwiftUI.Color(red: 0,     green: 196/255, blue: 154/255)  // #00C49A
        static let warn     = SwiftUI.Color(red: 245/255, green: 158/255, blue: 11/255)  // #F59E0B
        static let error    = SwiftUI.Color(red: 239/255, green: 68/255,  blue: 68/255)  // #EF4444

        // 中性色
        static let bg       = SwiftUI.Color(red: 247/255, green: 248/255, blue: 252/255) // #F7F8FC
        static let card     = SwiftUI.Color.white
        static let text     = SwiftUI.Color(red: 24/255,  green: 25/255,  blue: 42/255)  // #18192A
        static let sub      = SwiftUI.Color(red: 107/255, green: 114/255, blue: 128/255) // #6B7280
        static let border   = SwiftUI.Color(red: 228/255, green: 230/255, blue: 240/255) // #E4E6F0
        static let muted    = SwiftUI.Color(red: 238/255, green: 240/255, blue: 248/255) // #EEF0F8

        // 演唱页深色背景
        static let singingBg = SwiftUI.Color(red: 19/255,  green: 13/255,  blue: 8/255)  // #130D08
    }

    enum Radius {
        static let card: CGFloat = 20
        static let btn:  CGFloat = 14
        static let pill: CGFloat = 22
        static let chip: CGFloat = 9
    }
}
