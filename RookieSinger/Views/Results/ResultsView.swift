import SwiftUI

/// 演唱结果页（亮色 / 半深混合版）。
/// 上：分数 Hero；中：音高对比；下：分句 + CTA。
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
            // 深色顶渐变 + 亮色底
            LinearGradient(
                colors: [Theme.Color.singingBg, Theme.Color.bg],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header
                    ScoreHero(
                        score: vm.totalScore,
                        grade: vm.grade,
                        comment: vm.comment,
                        durationText: vm.durationText
                    )
                    .padding(.top, 8)

                    // 音高对比
                    sectionCard(title: "音高对比", subtitle: "原唱（虚）vs 你（实）") {
                        GeometryReader { geo in
                            let w = geo.size.width
                            let h: CGFloat = 110
                            PitchComparison(
                                melodyPoints: vm.compactMelody(width: w, height: h),
                                userPoints:   vm.compactUser(width: w, height: h)
                            )
                        }
                        .frame(height: 110)
                    }
                    .padding(.horizontal, 16)

                    // 分句成绩
                    sectionCard(title: "分句成绩", subtitle: "逐句回看，针对性练习") {
                        VStack(spacing: 10) {
                            ForEach(vm.phraseScores) { row in
                                PhraseScoreRow(phrase: row)
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    // CTA
                    ctaStack
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .padding(.bottom, 32)
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: - 顶部条
    private var header: some View {
        HStack {
            CircleIconButton(symbol: "chevron.left") { env.endSinging() }
            Spacer()
            Text("演唱结果")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            Spacer()
            CircleIconButton(symbol: "square.and.arrow.up") {}
        }
        .padding(.horizontal, 16)
    }

    // MARK: - 卡片容器
    @ViewBuilder
    private func sectionCard<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            content()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.Color.card)
        )
        .shadow(color: .black.opacity(0.04), radius: 14, x: 0, y: 4)
    }

    // MARK: - CTA 栈
    private var ctaStack: some View {
        VStack(spacing: 10) {
            Button {
                env.endSinging()
                // 再来一遍：重新开一个 session
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    env.startSinging(session.song)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .bold))
                    Text("再唱一遍")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                )
                .shadow(color: Theme.Color.primary.opacity(0.40),
                        radius: 18, x: 0, y: 8)
            }
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                secondaryButton(symbol: "heart",  title: "收藏")
                secondaryButton(symbol: "square.and.arrow.up", title: "分享录音")
                secondaryButton(symbol: "list.bullet", title: "歌曲详情")
            }
        }
    }

    private func secondaryButton(symbol: String, title: String) -> some View {
        Button {} label: {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.text)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.6)
            )
        }
        .buttonStyle(.plain)
    }
}
