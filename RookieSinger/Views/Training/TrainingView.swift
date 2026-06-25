import SwiftUI

/// "训练" Tab —— 今日训练计划 + Hero + 快捷入口
struct TrainingView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var vm = TrainingViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                greetingHeader
                heroCard
                tasksSection
                quickStartSection
                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - 顶部招呼
    private var greetingHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(vm.greeting)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text("今天也要唱得开心 · \(vm.remainingHint)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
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
                Text(String(vm.userName.prefix(1)))
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: - Hero 卡
    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("今日训练")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                    Text("约 \(vm.estimatedMinutes) 分钟")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("已完成 \(vm.completedCount) / \(vm.totalCount) 项")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.18), lineWidth: 6)
                        .frame(width: 70, height: 70)
                    Circle()
                        .trim(from: 0, to: vm.progressFraction)
                        .stroke(Color.white,
                                style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 70, height: 70)
                    Text("\(Int(vm.progressFraction * 100))%")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }

            // 进度条
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.18))
                        .frame(height: 6)
                    Capsule()
                        .fill(Color.white)
                        .frame(width: max(8, w * CGFloat(vm.progressFraction)), height: 6)
                }
            }
            .frame(height: 6)

            Button {
                if let firstActive = vm.tasks.first(where: { $0.status == .active })
                    ?? vm.tasks.first {
                    let song = MockDataService.songs.first { $0.id == 2 } ?? MockDataService.songs[0]
                    _ = firstActive
                    env.startSinging(song)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 13, weight: .bold))
                    Text("开始训练")
                        .font(.system(size: 14, weight: .bold))
                }
                .foregroundStyle(Theme.Color.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
                        .fill(.white)
                )
                .shadow(color: .black.opacity(0.10), radius: 14, x: 0, y: 6)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(LinearGradient(
                    colors: [Theme.Color.primary, Theme.Color.primary2],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
        )
        .shadow(color: Theme.Color.primary.opacity(0.32),
                radius: 22, x: 0, y: 10)
    }

    // MARK: - 任务列表
    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("训练任务")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Spacer()
                Text("查看全部")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.primary)
            }
            VStack(spacing: 8) {
                ForEach(vm.tasks) { task in
                    taskRow(task)
                }
            }
        }
    }

    private func taskRow(_ task: TaskItem) -> some View {
        HStack(spacing: 12) {
            GradIcon(
                gradColors: iconColors(for: task.status),
                symbol: task.iconSymbol,
                size: 40
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.text)
                Text("\(task.subtitle) · \(task.duration)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            Spacer()
            statusBadge(task.status)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 4, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 4, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 0.5)
        )
    }

    private func iconColors(for status: TaskStatus) -> [Color] {
        switch status {
        case .done:   return [Theme.Color.accent,
                              Color(red: 14/255,  green: 165/255, blue: 233/255)]
        case .active: return [Theme.Color.primary, Theme.Color.primary2]
        case .todo:   return [Theme.Color.sub, Color(red: 150/255, green: 158/255, blue: 180/255)]
        }
    }

    @ViewBuilder
    private func statusBadge(_ status: TaskStatus) -> some View {
        switch status {
        case .done:
            HStack(spacing: 3) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 12, weight: .bold))
                Text("已完成")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.accent)
        case .active:
            Text("开始")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
        case .todo:
            Text("未开始")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
        }
    }

    // MARK: - 快捷入口
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("快捷入口")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.Color.text)
            HStack(spacing: 10) {
                ForEach(vm.quickStarts) { q in
                    Button {
                        let song = MockDataService.songs[0]
                        env.startSinging(song)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            GradIcon(gradColors: q.gradColors, symbol: q.symbol, size: 38)
                            Text(q.title)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Theme.Color.text)
                            Text(q.subtitle)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.Color.sub)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.card - 4, style: .continuous)
                                .fill(Theme.Color.card)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.card - 4, style: .continuous)
                                .stroke(Theme.Color.border, lineWidth: 0.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
