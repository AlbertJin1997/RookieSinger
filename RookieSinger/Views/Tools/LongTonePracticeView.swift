import SwiftUI

/// 持续音：A4 目标 + 时长环 + 真实 cents 音准条 + 实时频率显示
struct LongTonePracticeView: View {
    let audio: ToolAudioController
    private let targetNote: String = "A4"
    private let targetHz: Double = 440.0
    private let targetSeconds: Double = 15

    @State private var elapsed: Double = 0
    @State private var isRunning: Bool = false
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 16) {
            // 圆环 + 目标音
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.18), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 240, height: 240)
                    .blur(radius: 18)

                Circle()
                    .stroke(Theme.Color.muted, lineWidth: 12)
                    .frame(width: 200, height: 200)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 200, height: 200)
                    .shadow(color: Theme.Color.primary.opacity(0.35), radius: 14, x: 0, y: 4)

                VStack(spacing: 4) {
                    Text(targetNote)
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    Text(String(format: "%.1fs / %.0fs", elapsed, targetSeconds))
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(Theme.Color.sub)
                    if let f = audio.liveFrequency {
                        Text(String(format: "%.1f Hz", f))
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Theme.Color.accent)
                    }
                }
            }
            .frame(height: 240)

            // cents 音准条（真实）
            centsBar

            // 当前 cents 数值 + 状态
            HStack(spacing: 10) {
                statChip(
                    title: "音准偏差",
                    value: centsText,
                    color: deviationColor
                )
                statChip(
                    title: "稳定度",
                    value: stabilityText,
                    color: Theme.Color.primary
                )
                statChip(
                    title: "音量",
                    value: volumeText,
                    color: Theme.Color.accent
                )
            }

            // 提示
            HStack {
                Image(systemName: isRunning ? "waveform.circle.fill" : "pause.circle")
                    .foregroundStyle(isRunning ? Theme.Color.accent : Theme.Color.sub)
                Text(isRunning
                     ? "保持稳定的气息，让音高稳定在 A4 附近"
                     : "点击开始后，对着麦克风持续发出 A4 音")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                    .lineLimit(2)
                Spacer()
            }
            .padding(12)
            .background(cardBg)

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    private var progress: CGFloat {
        CGFloat(min(elapsed / targetSeconds, 1))
    }

    private var centsValue: Double? {
        audio.liveCentsAboveA4
    }

    private var centsText: String {
        guard let c = centsValue else { return "—" }
        return String(format: "%+.0f¢", c)
    }

    private var deviationColor: Color {
        guard let c = centsValue else { return Theme.Color.sub }
        let a = abs(c)
        if a < 8 { return Theme.Color.accent }
        if a < 20 { return Theme.Color.warn }
        return Theme.Color.error
    }

    private var stabilityText: String {
        guard let c = centsValue else { return "—" }
        let a = abs(c)
        if a < 5  { return "极佳" }
        if a < 12 { return "良好" }
        if a < 25 { return "可用" }
        return "不稳"
    }

    private var volumeText: String {
        let amp = audio.amplitude
        if amp < 0.005 { return "静音" }
        if amp < 0.020 { return "轻" }
        if amp < 0.050 { return "中" }
        return "强"
    }

    // MARK: - 子视图
    @ViewBuilder
    private var centsBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("音准")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
                Text(centsText)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(deviationColor)
            }
            GeometryReader { geo in
                let w = geo.size.width
                let center = w / 2
                ZStack {
                    Capsule().fill(Theme.Color.muted)
                        .frame(height: 8)
                    if let c = centsValue {
                        let absPx = min(abs(c), 50) / 50.0 * center
                        Rectangle()
                            .fill(deviationColor)
                            .frame(width: max(2, absPx), height: 8)
                            .offset(x: c >= 0 ? center : center - absPx)
                            .animation(.easeOut(duration: 0.10), value: c)
                    }
                    Rectangle()
                        .fill(Theme.Color.text.opacity(0.5))
                        .frame(width: 1.5, height: 16)
                        .offset(x: center - 0.75)
                }
            }
            .frame(height: 16)
            HStack {
                Text("-50¢")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
                Text("目标 A4")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Spacer()
                Text("+50¢")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.Color.sub)
            }
        }
        .padding(14)
        .background(cardBg)
    }

    private func statChip(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.Color.muted)
        )
    }

    private var cardBg: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
            .fill(Theme.Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
    }

    private func bigButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    colors: [Theme.Color.primary, Theme.Color.primary2],
                    startPoint: .leading, endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
            )
            .shadow(color: Theme.Color.primary.opacity(0.35), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 定时器
    private func toggle() {
        if isRunning { stop() } else { start() }
    }
    private func start() {
        isRunning = true
        elapsed = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            elapsed = min(elapsed + 0.05, targetSeconds)
            if elapsed >= targetSeconds { stop() }
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
