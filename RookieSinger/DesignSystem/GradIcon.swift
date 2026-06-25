import SwiftUI

/// 渐变方形图标 —— 整个 App 里最常见的视觉单元。
/// SF Symbol + 双色线性渐变 + 软投影，模拟 Figma Make 中的 `GradIcon` 组件。
struct GradIcon: View {
    let gradColors: [Color]
    let symbol: String
    var size: CGFloat = 44

    var body: some View {
        let symbolSize = size * 0.46
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.30, style: .continuous)
                .fill(LinearGradient(
                    colors: gradColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: size, height: size)
                .shadow(color: (gradColors.first ?? .clear).opacity(0.32),
                        radius: size * 0.32, x: 0, y: size * 0.10)
            Image(systemName: symbol)
                .font(.system(size: symbolSize, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}
