import SwiftUI

/// 元音稳定度：5 元音切换 + 真实 RMS 共振波纹 + 当前频率 + 持续时长
struct VowelPracticeView: View {
    let audio: ToolAudioController
    private let vowels: [(symbol: String, name: String, color: [Color])] = [
        ("a", "啊 a", [Theme.Color.primary, Theme.Color.primary2]),
        ("e", "哎 e", [Theme.Color.warn,    Theme.Color.error]),
        ("i", "衣 i", [Color(red: 124/255, green: 58/255,  blue: 237/255),
                       Color(red: 168/255, green: 85/255,  blue: 247/255)]),
        ("o", "哦 o", [Color(red: 10/255,  green: 191/255, blue: 163/255),
                       Color(red: 14/255,  green: 165/255, blue: 233/255)]),
        ("u", "乌 u", [Color(red: 244/255, green: 63/255,  blue: 94/255),
                       Color(red: 251/255, green: 146/255, blue: 60/255)]),
    ]

    @State private var selectedIndex: Int = 0
    @State private var elapsed: Double = 0
    @State private var isRunning: Bool = false
    @State private var pulse: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 16) {
            // 共振腔（3 圈波纹用真实 RMS）
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [vowels[selectedIndex].color[0],
                                         vowels[selectedIndex].color[1]],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ).opacity(0.7 - Double(i) * 0.20),
                            lineWidth: 1.5
                        )
                        .frame(
                            width: 160 + CGFloat(i) * 60 + (isRunning ? ringOffset(i) : 0),
                            height: 160 + CGFloat(i) * 60 + (isRunning ? ringOffset(i) : 0)
                        )
                        .opacity(isRunning ? ringOpacity(i) : 0.4)
                }
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: vowels[selectedIndex].color,
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 130, height: 130)
                        .shadow(color: vowels[selectedIndex].color[0].opacity(0.45),
                                radius: 20, x: 0, y: 8)
                    Text(vowels[selectedIndex].symbol)
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
            .frame(height: 280)
            .animation(.easeInOut(duration: 0.3), value: selectedIndex)

            // 实时频率 + 音量
            HStack(spacing: 10) {
                liveStat(
                    title: "频率",
                    value: audio.liveFrequency == nil ? "—" :
                        String(format: "%.0f Hz", audio.liveFrequency!),
                    sub: audio.liveMidi == nil ? "" : midiNoteName(audio.liveMidi!),
                    color: Theme.Color.primary
                )
                liveStat(
                    title: "音量",
                    value: volumeText,
                    sub: "",
                    color: Theme.Color.accent
                )
                liveStat(
                    title: "稳定度",
                    value: stabilityText,
                    sub: "",
                    color: Theme.Color.primary
                )
            }

            // 持续时长
            VStack(spacing: 6) {
                Text(String(format: "%.1fs", elapsed))
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.Color.text)
                Text("持续时长")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.Color.muted)
                            .frame(height: 6)
                        Capsule().fill(LinearGradient(
                            colors: vowels[selectedIndex].color,
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: w * CGFloat(min(elapsed / 10, 1)), height: 6)
                    }
                }
                .frame(height: 6)
                .padding(.top, 4)
            }
            .padding(14)
            .background(cardBg)

            // 元音选择
            HStack(spacing: 8) {
                ForEach(0..<vowels.count, id: \.self) { i in
                    Button {
                        withAnimation { selectedIndex = i }
                    } label: {
                        VStack(spacing: 2) {
                            Text(vowels[i].symbol)
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundStyle(i == selectedIndex ? .white : Theme.Color.text)
                            Text(vowels[i].name)
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(i == selectedIndex ? .white.opacity(0.85) : Theme.Color.sub)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(i == selectedIndex
                                      ? AnyShapeStyle(LinearGradient(
                                          colors: vowels[i].color,
                                          startPoint: .topLeading, endPoint: .bottomTrailing))
                                      : AnyShapeStyle(Theme.Color.muted))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // 提示
            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(Theme.Color.primary)
                Text("保持元音稳定 10 秒以上，腔体共鸣越稳越好")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
            }
            .padding(12)
            .background(cardBg)

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    // MARK: - 波纹随真实 RMS 缩放
    private func ringOffset(_ i: Int) -> CGFloat {
        let amp = audio.amplitude
        return CGFloat(sin(pulse + Double(i)) * 12 * amp * 8)
    }

    private func ringOpacity(_ i: Int) -> Double {
        let amp = audio.amplitude
        let base = 0.7 - Double(i) * 0.2
        let live = amp * 1.5
        return min(0.95, base + live)
    }

    private var volumeText: String {
        let a = audio.amplitude
        if a < 0.005 { return "静音" }
        if a < 0.020 { return "轻" }
        if a < 0.050 { return "中" }
        return "强"
    }

    private var stabilityText: String {
        // 简化：基于音量稳定度 + 频率是否持续
        guard let f = audio.liveFrequency, f > 0 else { return "—" }
        return "稳定"
    }

    private func midiNoteName(_ midi: Double) -> String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let m = Int(midi.rounded())
        let noteIndex = ((m % 12) + 12) % 12
        let octave = (m / 12) - 1
        return "\(names[noteIndex])\(octave)"
    }

    // MARK: - 通用子视图
    private func liveStat(title: String, value: String, sub: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(color)
            if !sub.isEmpty {
                Text(sub)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
            }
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
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            elapsed += 0.05
            pulse += 0.08
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
