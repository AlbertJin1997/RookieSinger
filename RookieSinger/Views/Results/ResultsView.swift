import SwiftUI

/// 演唱结果页。对位设计稿 ResultsView：
/// - nav padding 52 16 16、gap 12
/// - Hero radius 28、padding 28 22 26、score 88pt tracking -3、grade 50x50 radius 15
/// - pitch card radius 22、padding 16 14 13
/// - phrase item radius 22 container、row padding 14 18、gap 13、icon 40x40 radius 12
/// - retry radius 16、secondary radius 15
struct ResultsView: View {
    let session: SingingSession
    @Environment(AppEnvironment.self) private var env
    @State private var vm: ResultsViewModel

    init(session: SingingSession) {
        self.session = session
        _vm = State(initialValue: ResultsViewModel())
    }

    var body: some View {
        @Bindable var vm = vm
        ZStack {
            Theme.Color.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    scoreHero
                    pitchCard
                    phraseList
                    ctaStack
                    Spacer(minLength: 48)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 48)
            }
        }
    }

    // MARK: - 顶部 nav（设计稿：padding 52 16 16）
    private var header: some View {
        HStack(spacing: 12) {
            CircleLightButton(symbol: "xmark") { env.endSinging() }
            Spacer()
            Text("练习结果")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.Color.text)
            Spacer()
            CircleLightButton(symbol: "square.and.arrow.up") {}
        }
        .padding(.top, 40)
        .padding(.bottom, 4)
    }

    // MARK: - Score Hero（设计稿：radius 28、padding 28 22 26、装饰圆 + score 88pt）
    private var scoreHero: some View {
        ZStack {
            // 装饰圆形
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 160, height: 160)
                .offset(x: 90, y: -60)
            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 120, height: 120)
                .offset(x: -60, y: 80)

            VStack(spacing: 14) {
                Text("\(session.song.title) · \(session.song.artist)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))

                HStack(alignment: .center, spacing: 16) {
                    Text("\(vm.totalScore)")
                        .font(.system(size: 88, weight: .black, design: .rounded))
                        .tracking(-3)
                        .foregroundStyle(.white)
                        .shadow(color: .white.opacity(0.30), radius: 20, x: 0, y: 4)
                    ZStack {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Color.white.opacity(0.25))
                            .frame(width: 50, height: 50)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(Color.white.opacity(0.5), lineWidth: 2)
                            )
                        Text(vm.grade)
                            .font(.system(size: 24, weight: .black))
                            .foregroundStyle(.white)
                    }
                }

                Text("「副歌部分很稳，继续加油！」")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 28)
        }
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Theme.Color.primary, Theme.Color.primary2,
                         Color(red: 255/255, green: 176/255, blue: 122/255)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .shadow(color: Theme.Color.primary.opacity(0.45), radius: 24, x: 0, y: 10)
    }

    // MARK: - 音高对比（设计稿：radius 22、padding 16 14 13）
    private var pitchCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("音准对比")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.Color.text)
            GeometryReader { geo in
                let w = geo.size.width
                let h: CGFloat = 88
                PitchComparison(
                    melodyPoints: vm.compactMelody(width: w, height: h),
                    userPoints:   vm.compactUser(width: w, height: h)
                )
            }
            .frame(height: 88)

            HStack(spacing: 18) {
                legendDot(color: Color(red: 176/255, green: 184/255, blue: 216/255),
                          width: 2, height: 2, label: "原唱")
                legendDot(color: Theme.Color.accent,
                          width: 2.5, height: 2.5, label: "我的演唱")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
    }

    private func legendDot(color: Color, width: CGFloat, height: CGFloat, label: String) -> some View {
        HStack(spacing: 6) {
            Rectangle()
                .fill(color)
                .frame(width: 22, height: height)
                .cornerRadius(2)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
        }
    }

    // MARK: - 分句成绩（设计稿：整卡 radius 22、row padding 14 18、gap 13、icon 40×40 radius 12）
    private var phraseList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("分句成绩")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.Color.text)
                .padding(.leading, 2)

            VStack(spacing: 0) {
                ForEach(Array(vm.phraseScores.enumerated()), id: \.element.id) { idx, p in
                    phraseRow(p)
                    if idx < vm.phraseScores.count - 1 {
                        Divider().padding(.leading, 70)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
        }
    }

    private func phraseRow(_ p: PhraseScore) -> some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(
                        colors: phraseGrad(for: p.score),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 40, height: 40)
                    .shadow(color: phraseColor(for: p.score).opacity(0.30), radius: 8, x: 0, y: 3)
                Text("\(p.score)")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(p.text)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.text)
                Text(p.note)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Theme.Color.sub)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }

    private func phraseColor(for score: Int) -> Color {
        switch score {
        case 90...:  Theme.Color.accent
        case 80..<90: Theme.Color.primary
        case 70..<80: Theme.Color.warn
        default:     Theme.Color.error
        }
    }

    private func phraseGrad(for score: Int) -> [Color] {
        switch score {
        case 90...:  return [Theme.Color.accent, Theme.Color.accent.opacity(0.7)]
        case 80..<90: return [Theme.Color.primary, Theme.Color.primary2]
        case 70..<80: return [Theme.Color.warn, Theme.Color.error]
        default:     return [Theme.Color.error, Color(red: 255/255, green: 154/255, blue: 86/255)]
        }
    }

    // MARK: - CTA 栈（设计稿：retry radius 16、secondary radius 15、back 无背景）
    private var ctaStack: some View {
        VStack(spacing: 10) {
            Button {
                env.endSinging()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    env.startSinging(session.song)
                }
            } label: {
                Text("再唱一遍")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .tracking(0.2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                    .shadow(color: Theme.Color.primary.opacity(0.45),
                            radius: 18, x: 0, y: 8)
            }
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                secondaryButton(symbol: "heart.fill", title: "收藏",
                                symbolColor: Theme.Color.error)
                secondaryButton(symbol: "square.and.arrow.up", title: "分享录音",
                                symbolColor: Theme.Color.accent)
            }
            .padding(.top, 4)

            Button { env.endSinging() } label: {
                Text("返回详情")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.sub)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
    }

    private func secondaryButton(symbol: String, title: String, symbolColor: Color) -> some View {
        Button {} label: {
            HStack(spacing: 7) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(symbolColor)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.text)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

/// 浅色圆形按钮（结果页 nav 用）
struct CircleLightButton: View {
    let symbol: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Theme.Color.card)
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(Theme.Color.border, lineWidth: 1))
                    .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
            }
        }
        .buttonStyle(.plain)
    }
}
