import SwiftUI

/// 音程跟唱：听辨 + 跟唱 双模式
/// - 听辨：系统播放音程，4 选 1
/// - 跟唱：系统播放基音，用户唱目标音，自动检测音程
struct IntervalPracticeView: View {
    let audio: ToolAudioController
    @State private var tonePlayer = TonePlayer()

    enum Mode: String, CaseIterable, Identifiable {
        case listen = "听辨"
        case sing   = "跟唱"
        var id: String { rawValue }
    }

    enum IntervalPick: String, CaseIterable, Hashable {
        case second = "二度"
        case third  = "三度"
        case fifth  = "五度"
        case octave = "八度"

        /// 半音数
        var semitones: Int {
            switch self {
            case .second: 2
            case .third:  4
            case .fifth:  7
            case .octave: 12
            }
        }
    }

    enum Feedback: Equatable {
        case correct
        case wrong(String)
    }

    // 通用
    @State private var mode: Mode = .listen
    @State private var round: Int = 1
    @State private var totalRounds: Int = 5
    @State private var score: Int = 0

    // 听辨
    @State private var currentRoot: String = "C4"
    @State private var currentTarget: IntervalPick = .second
    @State private var options: [IntervalPick] = []
    @State private var isPlaying: Bool = false
    @State private var feedback: Feedback?

    // 跟唱
    @State private var capturedRootMidi: Double? = nil
    @State private var capturedTopMidi: Double? = nil
    @State private var capturedInterval: Int? = nil
    @State private var singStep: SingStep = .captureRoot

    enum SingStep {
        case captureRoot   // 唱基音
        case captureTop    // 唱目标音
        case done
    }

    var body: some View {
        VStack(spacing: 14) {
            // 模式切换
            Picker("", selection: $mode) {
                ForEach(Mode.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)

            // 得分 / 进度
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("本轮").font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                    Text("\(round) / \(totalRounds)")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("得分").font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                    Text("\(score)")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.primary)
                }
            }
            .padding(14)
            .background(cardBg)

            switch mode {
            case .listen: listenContent
            case .sing:   singContent
            }
        }
        .onAppear {
            if options.isEmpty { nextRound() }
        }
    }

    // MARK: - 听辨模式
    @ViewBuilder
    private var listenContent: some View {
        VStack(spacing: 14) {
            VStack(spacing: 14) {
                Text("听辨音程")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                Text(currentRoot)
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.Color.text)
                Text("基音")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                Button { playInterval() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isPlaying ? "speaker.wave.3.fill" : "play.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                        Text(isPlaying ? "播放中…" : "点击播放")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(
                        LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .leading, endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    )
                    .shadow(color: Theme.Color.primary.opacity(0.35), radius: 14, x: 0, y: 6)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(cardBg)

            VStack(spacing: 10) {
                Text("选择音程")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                    .frame(maxWidth: .infinity, alignment: .leading)
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10),
                ], spacing: 10) {
                    ForEach(options, id: \.self) { opt in
                        optionButton(opt)
                    }
                }
            }

            if let f = feedback { feedbackBar(f) }

            Button { nextRound() } label: {
                Text("跳过这题")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                            .fill(Theme.Color.muted)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 跟唱模式
    @ViewBuilder
    private var singContent: some View {
        VStack(spacing: 14) {
            // 当前步骤
            VStack(spacing: 10) {
                Text(stepTitle)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.primary)
                Text(stepHint)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            .padding(.top, 4)

            // 当前检测到的音 + 实时 cents
            HStack(spacing: 12) {
                detectedTile(
                    title: "基音",
                    midi: capturedRootMidi,
                    color: Theme.Color.primary
                )
                Image(systemName: "arrow.right")
                    .foregroundStyle(Theme.Color.sub)
                detectedTile(
                    title: "目标音",
                    midi: capturedTopMidi,
                    color: Theme.Color.accent
                )
            }

            // 实时 liveMidi 显示
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("当前检测")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    if let midi = audio.liveMidi {
                        Text(midiNoteName(midi))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.Color.primary)
                        + Text(String(format: "  %.1f Hz", audio.liveFrequency ?? 0))
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.Color.sub)
                    } else {
                        Text("等待发声…")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.Color.sub)
                    }
                }
            }
            .padding(12)
            .background(cardBg)

            // 控制按钮
            HStack(spacing: 10) {
                Button {
                    captureTopNow()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: singStep == .captureTop
                              ? "checkmark.circle.fill"
                              : "hand.tap.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text(singStep == .captureRoot ? "锁定基音" : "判定音程")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .leading, endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .disabled(singStep == .done)
                .opacity(singStep == .done ? 0.5 : 1.0)

                Button {
                    resetSing()
                } label: {
                    Text("重置")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                                .fill(Theme.Color.muted)
                        )
                }
                .buttonStyle(.plain)
            }

            // 结果
            if singStep == .done, let interval = capturedInterval {
                resultCard(interval: interval)
            }
        }
        .onChange(of: singStep) { _, new in
            if new == .captureTop {
                // 用户已锁定基音，进入目标音采集
            }
        }
    }

    private var stepTitle: String {
        switch singStep {
        case .captureRoot: return "第一步 · 唱基音"
        case .captureTop:  return "第二步 · 唱目标音"
        case .done:        return "结果"
        }
    }

    private var stepHint: String {
        switch singStep {
        case .captureRoot:
            return "唱一个稳定的中音，工具会实时显示检测到的音高。"
        case .captureTop:
            return "保持这个基音不变，然后唱出比它高 X 度的目标音。\n唱完后点击「判定音程」。"
        case .done:
            return "检测完成，请查看下方结果。"
        }
    }

    private func detectedTile(title: String, midi: Double?, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.Color.sub)
            Text(midi == nil ? "—" : midiNoteName(midi!))
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(midi == nil ? Theme.Color.sub : color)
            Text(midi == nil ? "未检测" : String(format: "%.0f Hz", freq(forMidi: midi!)))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(Theme.Color.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                .fill(Theme.Color.muted)
        )
    }

    private func freq(forMidi midi: Double) -> Double {
        440.0 * pow(2.0, (midi - 69) / 12.0)
    }

    private func captureRootNow() {
        if let m = audio.liveMidi {
            capturedRootMidi = m
            singStep = .captureTop
        }
    }

    private func captureTopNow() {
        guard let m = audio.liveMidi else { return }
        switch singStep {
        case .captureRoot:
            capturedRootMidi = m
            singStep = .captureTop
        case .captureTop:
            guard let root = capturedRootMidi else {
                capturedRootMidi = m
                return
            }
            capturedTopMidi = m
            let interval = Int((m - root).rounded())
            capturedInterval = interval
            singStep = .done
            // 唱出有效音程（>=1 个半音）即得分
            if abs(interval) >= 1 { score += 20 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                nextRound()
            }
        case .done:
            break
        }
    }

    private func resetSing() {
        capturedRootMidi = nil
        capturedTopMidi = nil
        capturedInterval = nil
        singStep = .captureRoot
    }

    @ViewBuilder
    private func resultCard(interval: Int) -> some View {
        let name = intervalName(interval)
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.Color.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                    Text("检测到 \(interval) 个半音")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                Spacer()
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                .fill(Theme.Color.accent.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                .stroke(Theme.Color.accent.opacity(0.4), lineWidth: 0.5)
        )
    }

    private func intervalName(_ semitones: Int) -> String {
        switch semitones {
        case 0:  return "同度"
        case 1, 2:  return "二度"
        case 3, 4:  return "三度"
        case 5:  return "四度"
        case 6, 7:  return "五度"
        case 8, 9:  return "六度"
        case 10, 11: return "七度"
        case 12, 13, 14: return "八度"
        default: return "\(semitones) 半音"
        }
    }

    // MARK: - 听辨模式子组件
    private func optionButton(_ opt: IntervalPick) -> some View {
        Button { answer(opt) } label: {
            Text(opt.rawValue)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(feedback == nil ? Theme.Color.text : (
                    opt == currentTarget ? .white : Theme.Color.sub))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                        .fill(optionFill(opt))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                        .stroke(optionBorder(opt), lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .disabled(feedback != nil)
    }

    private func optionFill(_ opt: IntervalPick) -> AnyShapeStyle {
        if let f = feedback, f != .correct, opt == currentTarget {
            return AnyShapeStyle(LinearGradient(
                colors: [Theme.Color.accent, Theme.Color.accent.opacity(0.7)],
                startPoint: .leading, endPoint: .trailing))
        }
        return AnyShapeStyle(Theme.Color.muted)
    }

    private func optionBorder(_ opt: IntervalPick) -> Color {
        if let f = feedback, f != .correct, opt == currentTarget {
            return Theme.Color.accent
        }
        return Theme.Color.border
    }

    @ViewBuilder
    private func feedbackBar(_ f: Feedback) -> some View {
        HStack(spacing: 8) {
            Image(systemName: f == .correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(f == .correct ? Theme.Color.accent : Theme.Color.error)
            Text(feedbackText(f))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.Color.text)
            Spacer()
            Button("下一题") { nextRound() }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.Color.primary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill((f == .correct ? Theme.Color.accent : Theme.Color.error).opacity(0.10))
        )
    }

    private func feedbackText(_ f: Feedback) -> String {
        switch f {
        case .correct: return "回答正确！"
        case .wrong(let name): return "正确答案是 \(name)"
        }
    }

    // MARK: - 工具
    private func playInterval() {
        guard !isPlaying else { return }
        isPlaying = true
        let rootMidi = midiForNoteName(currentRoot)
        let targetMidi = rootMidi + currentTarget.semitones
        let freqs = [freq(forMidi: Double(rootMidi)),
                     freq(forMidi: Double(targetMidi))]
        Task {
            await tonePlayer.playSequence(frequencies: freqs, noteMs: 550, gapMs: 80)
            isPlaying = false
        }
    }

    /// "C4" / "A4" 这类音名 -> MIDI
    private func midiForNoteName(_ name: String) -> Int {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        var pitch = ""
        var octave = 4
        for ch in name {
            if ch.isLetter || ch == "#" { pitch.append(ch) }
            else if ch.isNumber { octave = Int(String(ch)) ?? 4 }
        }
        let noteIndex = names.firstIndex(of: pitch) ?? 0
        return (octave + 1) * 12 + noteIndex
    }

    private func answer(_ pick: IntervalPick) {
        if pick == currentTarget {
            score += 20
            feedback = .correct
        } else {
            feedback = .wrong(currentTarget.rawValue)
        }
    }

    private func nextRound() {
        feedback = nil
        if round >= totalRounds { round = 1 } else { round += 1 }
        currentRoot = ["C4", "D4", "E4", "F4", "G4", "A4"].randomElement() ?? "C4"
        currentTarget = IntervalPick.allCases.randomElement() ?? .second
        var pool = IntervalPick.allCases
        pool.removeAll { $0 == currentTarget }
        let distractors = Array(pool.shuffled().prefix(3))
        options = (distractors + [currentTarget]).shuffled()
        resetSing()
    }

    private func midiNoteName(_ midi: Double) -> String {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let m = Int(midi.rounded())
        let noteIndex = ((m % 12) + 12) % 12
        let octave = (m / 12) - 1
        return "\(names[noteIndex])\(octave)"
    }

    private var cardBg: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
            .fill(Theme.Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
    }
}
