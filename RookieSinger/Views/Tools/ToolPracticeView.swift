import SwiftUI

/// 工具练习页统一框架：顶部 bar + 描述 + 内容分发 + 底部 CTA。
/// 按 tool.id 路由到对应的工具练习组件。
struct ToolPracticeView: View {
    let tool: ToolItem
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Theme.Color.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        descriptionCard
                        Group {
                            switch tool.id {
                            case "metronome": MetronomePracticeView()
                            case "scale":     ScalePracticeView()
                            case "longtone":  LongTonePracticeView()
                            case "interval":  IntervalPracticeView()
                            case "vowel":     VowelPracticeView()
                            default:          VowelPracticeView() // fallback
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
        }
    }

    // MARK: - 顶部 bar
    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                ZStack {
                    Circle()
                        .fill(Theme.Color.card)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().stroke(Theme.Color.border, lineWidth: 0.5))
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                }
            }
            .buttonStyle(.plain)
            Spacer()
            Text(tool.name)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.Color.text)
            Spacer()
            Button {} label: {
                ZStack {
                    Circle()
                        .fill(Theme.Color.card)
                        .frame(width: 38, height: 38)
                        .overlay(Circle().stroke(Theme.Color.border, lineWidth: 0.5))
                    Image(systemName: "info.circle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.Color.sub)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Theme.Color.bg)
    }

    // MARK: - 描述卡
    private var descriptionCard: some View {
        HStack(spacing: 12) {
            GradIcon(gradColors: tool.gradColors, symbol: tool.symbol, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(tool.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text(tool.desc)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 0.5)
        )
    }
}
