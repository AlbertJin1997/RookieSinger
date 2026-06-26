import SwiftUI
import AudioToolbox

/// 节拍器：BPM 大圆 + 摆锤 + 拍点 + BPM 滑块 + 拍号 + 声音开关 + 实时音量
struct MetronomePracticeView: View {
    let audio: ToolAudioController
    @State private var bpm: Double = 90
    @State private var isRunning: Bool = false
    @State private var beat: Int = 0
    @State private var phase: Double = 0
    @State private var timer: Timer?
    @State private var soundOn: Bool = true
    @State private var beatsPerMeasure: Int = 4   // 2/4 3/4 4/4 6/8
    @State private var meterName: String = "4/4"

    var body: some View {
        VStack(spacing: 16) {
            // 摆锤 + BPM
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.18), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 240, height: 240)
                    .blur(radius: 18)

                Circle()
                    .stroke(Theme.Color.border, lineWidth: 10)
                    .frame(width: 200, height: 200)
                Circle()
                    .trim(from: 0, to: CGFloat(bpm) / 240.0)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 200, height: 200)

                VStack(spacing: 2) {
                    Text("\(Int(bpm))")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                    Text("BPM")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.Color.sub)
                }

                Capsule()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 6, height: 84)
                    .offset(y: -52)
                    .rotationEffect(.degrees(isRunning ? sin(phase * .pi * 2) * 35 : 0), anchor: .bottom)
                    .shadow(color: Theme.Color.primary.opacity(0.35), radius: 8, x: 0, y: 2)
            }
            .frame(height: 240)

            // 拍点
            HStack(spacing: 14) {
                ForEach(0..<beatsPerMeasure, id: \.self) { i in
                    Circle()
                        .fill(isRunning && i == beat ? Theme.Color.primary : Theme.Color.muted)
                        .frame(width: i == 0 ? 18 : 14, height: i == 0 ? 18 : 14)
                        .overlay(
                            Circle().stroke(isRunning && i == beat
                                            ? Theme.Color.primary.opacity(0.3)
                                            : Color.clear, lineWidth: 6)
                                .scaleEffect(isRunning && i == beat ? 1.6 : 1)
                        )
                        .animation(.easeOut(duration: 0.2), value: beat)
                }
            }

            // 拍号选择
            VStack(alignment: .leading, spacing: 6) {
                Text("拍号")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                HStack(spacing: 8) {
                    ForEach(["2/4", "3/4", "4/4", "6/8"], id: \.self) { sig in
                        Button { setMeter(sig) } label: {
                            Text(sig)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(sig == meterName ? .white : Theme.Color.text)
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(
                                    Capsule().fill(sig == meterName
                                                   ? AnyShapeStyle(LinearGradient(
                                                       colors: [Theme.Color.primary, Theme.Color.primary2],
                                                       startPoint: .leading, endPoint: .trailing))
                                                   : AnyShapeStyle(Theme.Color.muted))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // 速度
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("速度")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    Text("\(Int(bpm)) BPM")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.Color.primary)
                }
                Slider(value: $bpm, in: 40...220, step: 1)
                    .tint(Theme.Color.primary)
                    .onChange(of: bpm) { _, _ in restartIfRunning() }
            }
            .padding(14)
            .background(cardBg)

            // 声音反馈开关 + 实时输入音量
            HStack(spacing: 10) {
                // 声音开关
                Button { soundOn.toggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: soundOn ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text(soundOn ? "声音开" : "静音")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundStyle(soundOn ? Theme.Color.primary : Theme.Color.sub)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                            .fill(Theme.Color.muted)
                    )
                }
                .buttonStyle(.plain)

                // 实时音量条（基于音频 amplitude）
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Theme.Color.accent)
                        Text("输入")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Theme.Color.sub)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.Color.muted)
                                .frame(height: 6)
                            Capsule().fill(LinearGradient(
                                colors: [Theme.Color.accent, Theme.Color.primary],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .frame(width: max(2, geo.size.width * CGFloat(min(audio.amplitude * 5, 1))),
                                   height: 6)
                            .animation(.easeOut(duration: 0.08), value: audio.amplitude)
                        }
                    }
                    .frame(height: 6)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .padding(.horizontal, 10)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                        .fill(Theme.Color.muted)
                )
            }

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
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

    // MARK: - 拍号切换
    private func setMeter(_ sig: String) {
        meterName = sig
        switch sig {
        case "2/4": beatsPerMeasure = 2
        case "3/4": beatsPerMeasure = 3
        case "4/4": beatsPerMeasure = 4
        case "6/8": beatsPerMeasure = 6
        default:    beatsPerMeasure = 4
        }
        beat = 0
    }

    // MARK: - 定时器
    private func toggle() {
        if isRunning { stop() } else { start() }
    }
    private func start() {
        isRunning = true
        beat = 0
        phase = 0
        let interval = 60.0 / bpm
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { t in
            phase += 0.02 / interval
            if phase >= 1.0 {
                phase = 0
                beat = (beat + 1) % beatsPerMeasure
                tickHaptic()
            }
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    private func restartIfRunning() {
        if isRunning { start() }
    }
    private func tickHaptic() {
        guard soundOn else { return }
        let id: SystemSoundID = beat == 0 ? 1306 : 1304   // 重音 / 轻音
        AudioServicesPlaySystemSound(id)
    }
}
