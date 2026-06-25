import SwiftUI

/// ⭐ 跟唱练习页（沉浸深色）。对位设计稿 SingingView：
/// - top bar padding 50 16 10、pitch card margin 0 14 / padding 12 10 9 / radius 20
/// - play 72×36 ring 8px、4 控制按钮 44×44
/// - end btn padding 13 0、radius 14
/// - 整合真实麦克风采集（AVAudioEngine + 自相关 PitchDetector）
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
            Theme.Color.singingBg.ignoresSafeArea()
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
                audioStatusRow
                if vm.showModeTip && vm.mode == .speaker {
                    SpeakerWarningBar(text: "外放模式下，伴奏音量会自动降低，音准评估改为相对音准") {
                        vm.dismissTip()
                    }
                    .padding(.horizontal, 14)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                scoreRow
                pitchCanvasSection
                LyricsView(lines: vm.lyrics, activeIndex: vm.activeLyricIndex)
                    .padding(.horizontal, 22)
                Spacer(minLength: 0)
                controlBar
                finishButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 36)
            }
            .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
        .task { await vm.startLiveAudio() }
        .onDisappear { vm.stopLiveAudio() }
        .onChange(of: vm.progress) { _, new in
            if new >= 1 { env.finishSinging() }
        }
    }

    // MARK: - 顶部 bar（设计稿：padding 50 16 10、按钮 36×18 radius）
    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                CircleIconButton(symbol: "chevron.left") { env.endSinging() }
                Spacer()
                Text(session.song.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                CircleIconButton(symbol: "gearshape") {}
            }
            .padding(.horizontal, 16)
            .padding(.top, 40)
            .padding(.bottom, 10)

            HStack(spacing: 10) {
                Text(vm.currentTime)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 40, alignment: .leading)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.15))
                            .frame(height: 3)
                        Capsule()
                            .fill(LinearGradient(
                                colors: [Theme.Color.primary, Theme.Color.accent],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: max(0, w * CGFloat(vm.progress)), height: 3)
                            .shadow(color: Theme.Color.primary.opacity(0.55), radius: 6, x: 0, y: 0)
                    }
                }
                .frame(height: 3)
                Text(vm.totalTime)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 40, alignment: .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    // MARK: - 音频状态行
    @ViewBuilder
    private var audioStatusRow: some View {
        HStack {
            ModeToggle(mode: $vm.mode)
            Spacer()
            HStack(spacing: 6) {
                micDot
                Text(micLabel)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(micColor)
                if let cents = vm.liveCents {
                    Text("·")
                        .foregroundStyle(.white.opacity(0.4))
                    Text("\(cents >= 0 ? "+" : "")\(cents)¢")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(micColor)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.08)))
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private var micDot: some View {
        let isLive = vm.audioMode == .live && vm.liveFrequency != nil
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

    private var micLabel: String {
        switch vm.audioMode {
        case .mock:    return "模拟"
        case .live:    return vm.liveFrequency == nil ? "聆听中…" : "实时"
        case .denied:  return "麦克风未授权"
        case .error:   return "音频启动失败"
        }
    }

    private var micColor: Color {
        switch vm.audioMode {
        case .mock:    return .white.opacity(0.55)
        case .live:    return vm.liveFrequency == nil ? Theme.Color.warn : Theme.Color.accent
        case .denied:  return Theme.Color.error
        case .error:   return Theme.Color.error
        }
    }

    // MARK: - 分数行
    private var scoreRow: some View {
        HStack(spacing: 8) {
            Text("这一句")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
            Spacer()
            Text("\(vm.phraseScore)")
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 0)
            Text(scoreTip)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(scoreColor)
        }
        .padding(.horizontal, 22)
        .padding(.top, 6)
        .padding(.bottom, 6)
    }

    private var scoreColor: Color {
        vm.phraseScore >= 88 ? Theme.Color.accent :
        vm.phraseScore >= 80 ? Theme.Color.primary :
        vm.phraseScore >= 70 ? Theme.Color.warn : Theme.Color.error
    }

    private var scoreTip: String {
        vm.phraseScore >= 88 ? "继续保持 ✨" :
        vm.phraseScore >= 74 ? "稍偏低" : "注意音高"
    }

    // MARK: - 音高画布（设计稿：margin 0 14 / padding 12 10 9 / radius 20）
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
        .frame(height: 130)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 14)
    }

    // MARK: - 控制条（设计稿：play 72/36、4 控制 44/14、controls padding 8 20 36）
    private var controlBar: some View {
        VStack(spacing: 20) {
            Button { vm.togglePlay() } label: {
                ZStack {
                    Circle()
                        .stroke(Theme.Color.primary.opacity(0.22), lineWidth: 8)
                        .frame(width: 88, height: 88)
                    Circle()
                        .fill(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 72, height: 72)
                        .shadow(color: Theme.Color.primary.opacity(0.55),
                                radius: 18, x: 0, y: 8)
                    Image(systemName: vm.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(.white)
                        .offset(x: vm.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(.plain)

            HStack(spacing: 0) {
                controlIcon(symbol: "mic.fill",       grad: [Theme.Color.error, Theme.Color.primary2], label: "录音")
                controlIcon(symbol: "music.note",     grad: [Theme.Color.sub, Theme.Color.sub],         label: "移调")
                controlIcon(symbol: "speedometer",    grad: [Theme.Color.sub, Theme.Color.sub],         label: "速度")
                controlIcon(symbol: "arrow.counterclockwise",
                                                                grad: [Theme.Color.sub, Theme.Color.sub],         label: "重唱")
            }
        }
    }

    private func controlIcon(symbol: String, grad: [Color], label: String) -> some View {
        VStack(spacing: 7) {
            GradIcon(gradColors: grad, symbol: symbol, size: 44)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {}
    }

    // MARK: - 结束按钮（设计稿：padding 13 0、radius 14）
    private var finishButton: some View {
        Button {
            env.finishSinging()
        } label: {
            Text("结束并查看结果")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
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
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1))
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .buttonStyle(.plain)
    }
}
