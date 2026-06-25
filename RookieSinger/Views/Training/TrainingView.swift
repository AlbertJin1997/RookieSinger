import SwiftUI

/// "训练" Tab —— 今日训练计划 + Hero + 快捷入口
/// 对位设计稿 TrainingTab：gap 22、Hero radius 24 + 装饰圆、task 18/15/16/13、quick 20/18/16
struct TrainingView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var vm = TrainingViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                greetingHeader
                heroCard
                tasksSection
                quickStartSection
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - 顶部招呼
    private var greetingHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 1) {
                Text(vm.greeting)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                Text(vm.userName)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.Color.text)
                    .tracking(-0.4)
            }
            Spacer()
            // 头像
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 42, height: 42)
                    .shadow(color: Theme.Color.primary.opacity(0.40), radius: 14, x: 0, y: 4)
                Image(systemName: "person.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: - Hero 卡（设计稿：radius 24, padding 22/22/20, 装饰圆 + 装饰进度条 + glow）
    private var heroCard: some View {
        ZStack {
            // 装饰圆形
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 120, height: 120)
                .offset(x: 80, y: -50)
            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 90, height: 90)
                .offset(x: 70, y: 90)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("今日进度")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.75))
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(vm.completedCount)")
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .tracking(-0.5)
                                .foregroundStyle(.white)
                            Text("/\(vm.totalCount) 完成")
                                .font(.system(size: 18, weight: .regular))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11, weight: .semibold))
                        Text("约 \(vm.estimatedMinutes) 分钟")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.18))
                    )
                }

                // 进度条
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.22))
                            .frame(height: 6)
                        Capsule()
                            .fill(.white)
                            .frame(width: max(8, w * CGFloat(vm.progressFraction)), height: 6)
                            .shadow(color: .white.opacity(0.6), radius: 6, x: 0, y: 0)
                    }
                }
                .frame(height: 6)

                Text("再完成 \(max(vm.totalCount - vm.completedCount, 0)) 项达成今日目标")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(22)
        }
        .background(
            LinearGradient(
                colors: [Theme.Color.primary, Color(red: 255/255, green: 124/255, blue: 69/255),
                         Color(red: 255/255, green: 176/255, blue: 122/255)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
        )
        .shadow(color: Theme.Color.primary.opacity(0.40), radius: 22, x: 0, y: 10)
    }

    // MARK: - 任务列表
    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("训练清单")
                .font(.system(size: 17, weight: .bold))
                .tracking(-0.2)
                .foregroundStyle(Theme.Color.text)
            VStack(spacing: 10) {
                ForEach(vm.tasks) { task in
                    taskRow(task)
                }
            }
        }
    }

    private func taskRow(_ task: TaskItem) -> some View {
        Button {
            guard task.status != .done else { return }
            let song = MockDataService.songs.first { $0.id == 2 } ?? MockDataService.songs[0]
            env.startSinging(song)
        } label: {
            HStack(spacing: 13) {
                taskIcon(task)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(task.status == .done ? Theme.Color.sub : Theme.Color.text)
                        .strikethrough(task.status == .done)
                    Text(task.subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) {
                    Text(task.duration)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                    if task.status == .active {
                        Text("进行中")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(
                                    colors: [Theme.Color.primary, Theme.Color.primary2],
                                    startPoint: .leading, endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                            )
                    } else if task.status == .done {
                        HStack(spacing: 2) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 9, weight: .bold))
                            Text("完成")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(Theme.Color.accent)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                    .stroke(task.status == .active ? Theme.Color.primary.opacity(0.35) : Theme.Color.border,
                            lineWidth: task.status == .active ? 1.5 : 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .disabled(task.status == .done)
    }

    @ViewBuilder
    private func taskIcon(_ task: TaskItem) -> some View {
        switch task.status {
        case .done:
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Theme.Color.accent.opacity(0.10))
                    .frame(width: 42, height: 42)
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.Color.accent)
            }
        case .active:
            GradIcon(
                gradColors: [Theme.Color.primary, Theme.Color.primary2],
                symbol: task.iconSymbol,
                size: 42
            )
        case .todo:
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Theme.Color.muted)
                    .frame(width: 42, height: 42)
                Image(systemName: task.iconSymbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.Color.sub)
            }
        }
    }

    // MARK: - 快捷入口
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速开始")
                .font(.system(size: 17, weight: .bold))
                .tracking(-0.2)
                .foregroundStyle(Theme.Color.text)
            HStack(spacing: 12) {
                ForEach(vm.quickStarts) { q in
                    Button {
                        let song = MockDataService.songs[0]
                        env.startSinging(song)
                    } label: {
                        VStack(alignment: .leading, spacing: 0) {
                            GradIcon(gradColors: q.gradColors, symbol: q.symbol, size: 42)
                            Text(q.title)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Theme.Color.text)
                                .padding(.top, 12)
                            Text(q.subtitle)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Theme.Color.sub)
                                .padding(.top, 3)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 18)
                        .padding(.bottom, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                                .fill(Theme.Color.card)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                                .stroke(Theme.Color.border, lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
