import SwiftUI

/// 耳机 / 外放 模式切换 pill
struct ModeToggle: View {
    @Binding var mode: SingingMode

    var body: some View {
        HStack(spacing: 4) {
            ForEach(SingingMode.allCases) { m in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        mode = m
                    }
                } label: {
                    Text(m.label)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(mode == m ? .white : Color.white.opacity(0.65))
                        .frame(width: 56, height: 28)
                        .background(
                            Group {
                                if mode == m {
                                    Capsule(style: .continuous)
                                        .fill(LinearGradient(
                                            colors: [Theme.Color.primary, Theme.Color.primary2],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ))
                                        .shadow(color: Theme.Color.primary.opacity(0.45),
                                                radius: 12, x: 0, y: 4)
                                }
                            }
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
    }
}
