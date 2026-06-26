import SwiftUI

/// 音阶练习：C 大调 8 键滚动 + 用户实唱 cents 偏差 + 模式 + 速度
struct ScalePracticeView: View {
    let audio: ToolAudioController
    private let notes = ["C", "D", "E", "F", "G", "A", "B", "C'"]
    /// 每个音的 MIDI（C4=60, D4=62, ..., C5=72）
    private let midis: [Double] = [60, 62, 64, 65, 67, 69, 71, 72]

    @State private var currentIndex: Int = 0
    @State private var isRunning: Bool = false
    @State private var direction: Int = 1
    @State private var speed: Double = 1.0
    @State private var loop: Int = 0
    @State private var score: Int = 88
    @State private var tick: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 16) {
            // 当前音 + 实唱偏差
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.18), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 200, height: 200)
                    .blur(radius: 16)

                Circle()
                    .stroke(Theme.Color.border, lineWidth: 1)
                    .frame(width: 180, height: 180)
                VStack(spacing: 4) {
                    Text(notes[currentIndex])
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    Text("目标音 · MIDI \(Int(midis[currentIndex]))")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
            }
            .frame(height: 200)

            // cents 偏差条（用户实唱 vs 当前目标）
            centsBar
                .padding(.horizontal, 4)

            // 8 键键盘
            HStack(spacing: 4) {
                ForEach(0..<notes.count, id: \.self) { i in
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(i == currentIndex
                                  ? AnyShapeStyle(LinearGradient(
                                      colors: [Theme.Color.primary, Theme.Color.primary2],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
                                  : AnyShapeStyle(Theme.Color.card))
                            .frame(height: 90)
                            .shadow(color: i == currentIndex
                                    ? Theme.Color.primary.opacity(0.35) : .clear,
                                    radius: 10, x: 0, y: 4)
                        Text(notes[i])
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(i == currentIndex ? .white : Theme.Color.text)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Theme.Color.border, lineWidth: 0.5)
                    )
                }
            }

            // 模式
            HStack(spacing: 8) {
                modeChip("上行",  active: direction == 1)  { direction = 1;  reset() }
                modeChip("下行",  active: direction == -1) { direction = -1; reset() }
                modeChip("循环",  active: loop == 1)       { loop = 1 - loop }
            }

            // 速度
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("速度")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    Text(String(format: "%.1fx", speed))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.Color.primary)
                }
                Slider(value: $speed, in: 0.5...2.0, step: 0.1)
                    .tint(Theme.Color.primary)
                    .onChange(of: speed) { _, _ in restartIfRunning() }
            }
            .padding(14)
            .background(cardBg)

            // 实时得分
            HStack {
                Image(systemName: "waveform")
                    .foregroundStyle(Theme.Color.accent)
                Text("本音得分")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
                Text("\(score)")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(scoreColor)
            }
            .padding(14)
            .background(cardBg)

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    // MARK: - cents 偏差条
    @ViewBuilder
    private var centsBar: some View {
        let liveMidi = audio.liveMidi ?? midis[currentIndex]
        let targetMidi = midis[currentIndex]
        let cents = (liveMidi - targetMidi) * 100
        let absCents = min(abs(cents), 50)
        let isVoiced = audio.liveFrequency != nil
        let color: Color = {
            if !isVoiced { return Theme.Color.sub }
            if absCents < 8 { return Theme.Color.accent }
            if absCents < 20 { return Theme.Color.warn }
            return Theme.Color.error
        }()
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("音准偏差")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
                Text(isVoiced ? String(format: "%+.0f¢  (%@)", cents, midiNoteName(liveMidi))
                              : "等待发声…")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(color)
            }
            ZStack {
                GeometryReader { geo in
                    let w = geo.size.width
                    let mid = w / 2
                    // 中心线
                    Rectangle()
                        .fill(Theme.Color.border)
                        .frame(width: 1, height: 14)
                        .offset(x: mid - 0.5)
                    // ±50¢ 边界
                    Capsule()
                        .fill(Theme.Color.muted)
                        .frame(height: 8)
                    // 偏差条
                    Rectangle()
                        .fill(color)
                        .frame(width: max(3, abs(CGFloat(cents) / 50.0) * mid),
                               height: 8)
                        .offset(x: cents >= 0
                                ? mid
                                : mid - abs(CGFloat(cents) / 50.0) * mid)
                        .animation(.easeOut(duration: 0.10), value: cents)
                }
                .frame(height: 14)
            }
        }
        .padding(12)
        .background(cardBg)
    }

    private func midiNoteName(_ midi: Double) -> String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let m = Int(midi.rounded())
        let noteIndex = ((m % 12) + 12) % 12
        let octave = (m / 12) - 1
        return "\(names[noteIndex])\(octave)"
    }

    private var scoreColor: Color {
        switch score {
        case 85...:  Theme.Color.accent
        case 70..<85: Theme.Color.warn
        default:     Theme.Color.error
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

    private func modeChip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(active ? .white : Theme.Color.text)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(
                    Capsule().fill(active
                                  ? AnyShapeStyle(LinearGradient(
                                      colors: [Theme.Color.primary, Theme.Color.primary2],
                                      startPoint: .leading, endPoint: .trailing))
                                  : AnyShapeStyle(Theme.Color.muted))
                )
        }
        .buttonStyle(.plain)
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
        currentIndex = direction == 1 ? 0 : notes.count - 1
        let interval = 0.6 / speed
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            advance()
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    private func reset() {
        currentIndex = direction == 1 ? 0 : notes.count - 1
    }
    private func restartIfRunning() {
        if isRunning { start() }
    }
    private func advance() {
        let next = currentIndex + direction
        if next < 0 || next >= notes.count {
            if loop == 1 {
                direction = -direction
                currentIndex = max(0, min(notes.count - 1, currentIndex + direction))
            } else {
                stop()
                return
            }
        } else {
            currentIndex = next
        }
        // 实时得分：根据 cents 偏差计算
        if let liveM = audio.liveMidi {
            let cents = abs(liveM - midis[currentIndex]) * 100
            let computed = max(0, min(100, 100 - Int(cents * 1.5)))
            score = (score + computed) / 2
        } else {
            score = max(60, min(100, score + Int.random(in: -4...4)))
        }
    }
}
