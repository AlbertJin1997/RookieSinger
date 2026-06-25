import SwiftUI

/// 音程跟唱：听一个音程 + 4 选 1 答题
struct IntervalPracticeView: View {
    private let intervals: [(name: String, semitones: Int)] = [
        ("二度", 2), ("三度", 4), ("五度", 7), ("八度", 12),
        ("六度", 9), ("七度", 11),
    ]
    @State private var score: Int = 0
    @State private var round: Int = 1
    @State private var totalRounds: Int = 5
    @State private var currentRoot: String = "C4"
    @State private var currentTarget: IntervalPick = .second
    @State private var options: [IntervalPick] = []
    @State private var feedback: Feedback?
    @State private var isPlaying: Bool = false

    enum IntervalPick: String, CaseIterable, Hashable {
        case second = "二度", third = "三度", fifth = "五度", octave = "八度"
    }

    enum Feedback: Equatable {
        case correct
        case wrong(String)
    }

    var body: some View {
        VStack(spacing: 16) {
            // 得分 / 进度
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("本轮")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                    Text("\(round) / \(totalRounds)")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("得分")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                    Text("\(score)")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.primary)
                }
            }
            .padding(14)
            .background(cardBg)

            // 当前题目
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
                // 播放按钮
                Button {
                    playInterval()
                } label: {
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

            // 选项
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

            // 反馈条
            if let f = feedback {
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

            // 跳过
            Button {
                nextRound()
            } label: {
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

    private var cardBg: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
            .fill(Theme.Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
    }

    private func optionButton(_ opt: IntervalPick) -> some View {
        Button {
            answer(opt)
        } label: {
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

    private func feedbackText(_ f: Feedback) -> String {
        switch f {
        case .correct: return "回答正确！"
        case .wrong(let name): return "正确答案是 \(name)"
        }
    }

    // MARK: - 游戏逻辑
    private func playInterval() {
        guard !isPlaying else { return }
        isPlaying = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            isPlaying = false
        }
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
        // 构造 4 个选项（包含正确答案 + 3 个干扰）
        var pool = IntervalPick.allCases
        pool.removeAll { $0 == currentTarget }
        let distractors = Array(pool.shuffled().prefix(3))
        options = (distractors + [currentTarget]).shuffled()
    }
}
