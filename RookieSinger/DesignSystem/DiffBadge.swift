import SwiftUI

/// 难度徽章：新手（青绿）/ 进阶（橙）/ 高阶（红）
struct DiffBadge: View {
    let level: Difficulty

    var body: some View {
        Text(level.rawValue)
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.13),
                        in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    private var color: Color {
        switch level {
        case .newbie:       Theme.Color.accent
        case .intermediate: Theme.Color.warn
        case .advanced:     Theme.Color.error
        }
    }
}
