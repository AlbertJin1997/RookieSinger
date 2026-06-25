import SwiftUI

/// ⭐ 跟唱练习页（沉浸深色）。
/// 整个 App 的"演出舞台"：实时音高曲线 + 歌词 + 播放控制。
struct SingingView: View {
    let session: SingingSession
    @Environment(AppEnvironment.self) private var env
    @State private var vm: SingingViewModel

    init(session: SingingSession) {
        self.session = session
        _vm = State(initialValue: SingingViewModel())
    }

    var body: some View {
        @Bindable var vm = vm
        ZStack {
            // 背景
            Theme.Color.singingBg.ignoresSafeArea()
            // 顶部一抹橙色光晕
            RadialGradient(
                colors: [Theme.Color.primary.opacity(0.18), .clear],
                center: .top,
                startRadius: 40,
                endRadius: 320
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 16) {
                topBar
                if vm.showModeTip && vm.mode == .speaker {
                    SpeakerWarningBar(text: "外放模式下，伴奏音量会自动降低，音准评估改为相对音准") {
                        vm.dismissTip()
                    }
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                scoreRow
                pitchCanvasSection
                LyricsView(lines: vm.lyrics, activeIndex: vm.activeLyricIndex)
                    .padding(.horizontal, 24)
                Spacer(minLength: 0)
                controlBar
                finishButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
            }
            .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
        .onChange(of: vm.progress) { _, new in
            if new >= 1 {
                env.finishSinging()
            }
        }
    }

    // MARK: - 子视图
    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                CircleIconButton(symbol: "chevron.left") { env.endSinging() }
                Spacer()
                Text(session.song.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                CircleIconButton(symbol: "gearshape") {}
            }
            .padding(.horizontal, 16)

            HStack(spacing: 10) {
                Text(vm.currentTime)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 40, alignment: .leading)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.10))
                            .frame(height: 3)
                        Capsule()
                            .fill(LinearGradient(
                                colors: [Theme.Color.primary, Theme.Color.primary2],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: max(0, w * CGFloat(vm.progress)), height: 3)
                    }
                }
                .frame(height: 3)
                Text(vm.totalTime)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 40, alignment: .trailing)
            }
            .padding(.horizontal, 16)
        }
    }

    private var scoreRow: some View {
        HStack {
            ModeToggle(mode: $vm.mode)
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "waveform")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.Color.accent)
                Text("本句 \(vm.phraseScore)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(Color.white.opacity(0.08))
            )
        }
        .padding(.horizontal, 16)
    }

    private var pitchCanvasSection: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            PitchCanvas(
                melodyPoints: vm.melodyPoints(width: w, height: h),
                userPoints:   vm.userPoints(width: w, height: h),
                progress:     vm.progress,
                dark: true
            )
        }
        .frame(height: 160)
        .padding(.horizontal, 16)
    }

    private var controlBar: some View {
        HStack(spacing: 28) {
            smallControl(symbol: "backward.end.fill")
            smallControl(symbol: "tortoise.fill")
            Button { vm.togglePlay() } label: {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 72, height: 72)
                        .shadow(color: Theme.Color.primary.opacity(0.55),
                                radius: 22, x: 0, y: 10)
                    Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(.white)
                        .offset(x: vm.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(.plain)
            smallControl(symbol: "hare.fill")
            smallControl(symbol: "forward.end.fill")
        }
    }

    private func smallControl(symbol: String) -> some View {
        Button {} label: {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 44, height: 44)
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .buttonStyle(.plain)
    }

    private var finishButton: some View {
        Button {
            env.finishSinging()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                Text("结束并查看结果")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                    .stroke(Color.white.opacity(0.25), lineWidth: 0.6)
            )
        }
        .buttonStyle(.plain)
    }
}

/// 顶部圆形图标按钮
struct CircleIconButton: View {
    let symbol: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 38, height: 38)
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .buttonStyle(.plain)
    }
}
