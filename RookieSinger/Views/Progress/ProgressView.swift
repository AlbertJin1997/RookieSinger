import SwiftUI
import Charts

/// "进度" Tab —— 连续打卡 + 综合统计 + 7 天趋势 + 成就徽章
struct ProgressView: View {
    @State private var vm = ProgressViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                streakHero
                statGrid
                trendCard
                achievementCard
                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - 连续打卡 Hero
    private var streakHero: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("我的进度")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                    Text(vm.greetingSubtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                Spacer()
            }
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 72, height: 72)
                        .shadow(color: Theme.Color.primary.opacity(0.45),
                                radius: 18, x: 0, y: 6)
                    VStack(spacing: 0) {
                        Text("\(vm.streakDays)")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Text("天")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("连续打卡")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.Color.text)
                    Text("今日已练 \(vm.todayMinutes) 分钟，离目标还差 12 分钟")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                        .fixedSize(horizontal: false, vertical: true)
                    // 今日进度
                    GeometryReader { geo in
                        let w = geo.size.width
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.Color.muted)
                                .frame(height: 6)
                            Capsule().fill(LinearGradient(
                                colors: [Theme.Color.primary, Theme.Color.primary2],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: w * 0.6, height: 6)
                        }
                    }
                    .frame(height: 6)
                }
                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
        }
    }

    // MARK: - 统计卡 3 列
    private var statGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(vm.stats) { stat in
                VStack(alignment: .leading, spacing: 8) {
                    GradIcon(gradColors: stat.gradColors, symbol: stat.symbol, size: 36)
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(stat.value)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(Theme.Color.text)
                        Text(stat.unit)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.Color.sub)
                    }
                    Text(stat.title)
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
        }
    }

    // MARK: - 趋势图
    private var trendCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("近 7 天音准")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text("平均得分走势")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            Chart {
                ForEach(vm.trend) { p in
                    LineMark(
                        x: .value("Day", p.day),
                        y: .value("Score", p.score)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))

                    PointMark(
                        x: .value("Day", p.day),
                        y: .value("Score", p.score)
                    )
                    .foregroundStyle(Theme.Color.primary)
                    .symbolSize(50)

                    AreaMark(
                        x: .value("Day", p.day),
                        y: .value("Score", p.score)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.30),
                                 Theme.Color.primary.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                }
            }
            .chartYScale(domain: 0...vm.trendMaxScore)
            .frame(height: 160)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 0.5)
        )
    }

    // MARK: - 成就
    private var achievementCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("成就徽章")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text("已解锁 \(vm.achievements.filter(\.unlocked).count) / \(vm.achievements.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(vm.achievements) { a in
                    achievementCell(a)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 0.5)
        )
    }

    private func achievementCell(_ a: Achievement) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(a.unlocked
                          ? LinearGradient(
                              colors: [Theme.Color.primary, Theme.Color.primary2],
                              startPoint: .topLeading,
                              endPoint: .bottomTrailing)
                          : LinearGradient(
                              colors: [Theme.Color.muted, Theme.Color.muted],
                              startPoint: .topLeading,
                              endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Text(a.emoji)
                    .font(.system(size: 22))
                    .grayscale(a.unlocked ? 0 : 1)
                    .opacity(a.unlocked ? 1 : 0.6)
            }
            Text(a.name)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(a.unlocked ? Theme.Color.text : Theme.Color.sub)
            Text(a.desc)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
    }
}
