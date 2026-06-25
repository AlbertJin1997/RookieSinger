import SwiftUI

/// 工具练习页统一框架：顶部 bar + 描述 + 内容分发 + 底部 CTA。
/// 按 tool.id 路由到对应的工具练习组件。
/// 共享一个 ToolAudioController，给所有需要麦克风的工具页用。
struct ToolPracticeView: View {
    let tool: ToolItem
    let onClose: () -> Void
    @State private var audio = ToolAudioController()

    var body: some View {
        ZStack {
            Theme.Color.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                micStatusBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        descriptionCard
                        Group {
                            switch tool.id {
                            case "metronome": MetronomePracticeView(audio: audio)
                            case "scale":     ScalePracticeView(audio: audio)
                            case "longtone":  LongTonePracticeView(audio: audio)
                            case "interval":  IntervalPracticeView(audio: audio)
                            case "vowel":     VowelPracticeView(audio: audio)
                            default:          VowelPracticeView(audio: audio)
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
        .task { await audio.start() }
        .onDisappear { audio.stop() }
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

    // MARK: - 麦克风状态条
    private var micStatusBar: some View {
        HStack(spacing: 8) {
            micDot
            Text(micText)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(micColor)
            Spacer()
            if let cents = audio.liveCentsAboveA4 {
                Text("\(formatCents(cents))")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(micColor)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Theme.Color.muted)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var micDot: some View {
        let isLive = audio.mode == .running && audio.liveFrequency != nil
        ZStack {
            Circle()
                .fill(micColor.opacity(0.3))
                .frame(width: 14, height: 14)
                .scaleEffect(isLive ? 1.6 : 1.0)
                .opacity(isLive ? 0 : 0.6)
                .animation(
                    isLive ? .easeOut(duration: 1.0).repeatForever(autoreverses: false) : .default,
                    value: isLive
                )
            Circle()
                .fill(micColor)
                .frame(width: 8, height: 8)
        }
    }

    private var micText: String {
        switch audio.mode {
        case .idle:           return "麦克风待机"
        case .running:        return audio.liveFrequency == nil ? "聆听中…" : "实时采集"
        case .denied:         return "麦克风未授权"
        case .error(let msg): return "启动失败：\(msg)"
        }
    }

    private var micColor: Color {
        switch audio.mode {
        case .idle:    return Theme.Color.sub
        case .running: return audio.liveFrequency == nil ? Theme.Color.warn : Theme.Color.accent
        case .denied:  return Theme.Color.error
        case .error:   return Theme.Color.error
        }
    }

    private func formatCents(_ cents: Double) -> String {
        let intVal = Int(cents.rounded())
        return "\(intVal >= 0 ? "+" : "")\(intVal)¢"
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
