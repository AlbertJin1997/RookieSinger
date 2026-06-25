import SwiftUI

/// 跟唱歌词 —— 三行展示，当前句高亮（白色 + 阴影），前后句灰
struct LyricsView: View {
    let lines: [LyricLine]
    let activeIndex: Int

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(displayLines.enumerated()), id: \.offset) { _, slot in
                Text(slot.text)
                    .font(.system(size: slot.fontSize,
                                  weight: slot.weight,
                                  design: .rounded))
                    .foregroundStyle(slot.color)
                    .shadow(color: slot.isActive ? .black.opacity(0.5) : .clear,
                            radius: 8, x: 0, y: 0)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .animation(.easeInOut(duration: 0.25), value: activeIndex)
            }
        }
        .frame(height: 140)
    }

    // MARK: - 派生
    private struct Slot {
        let text: String
        let fontSize: CGFloat
        let weight: Font.Weight
        let color: Color
        let isActive: Bool
    }

    private var displayLines: [Slot] {
        guard !lines.isEmpty else { return [] }
        // 上中下三行
        let prev = lines[max(activeIndex - 1, 0)]
        let cur  = lines[min(activeIndex, lines.count - 1)]
        let next = lines[min(activeIndex + 1, lines.count - 1)]
        return [
            Slot(text: prev.text, fontSize: 15, weight: .regular, color: .white.opacity(0.35), isActive: false),
            Slot(text: cur.text,  fontSize: 22, weight: .bold,    color: .white,                isActive: true),
            Slot(text: next.text, fontSize: 15, weight: .regular, color: .white.opacity(0.35), isActive: false),
        ]
    }
}
