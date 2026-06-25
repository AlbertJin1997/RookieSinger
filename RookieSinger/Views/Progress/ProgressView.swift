import SwiftUI
import Charts

/// "进度" Tab —— 连续打卡 + 综合统计 + 7 天趋势 + 成就徽章
/// 对位设计稿 ProgressTab：streak 卡 radius 20、stat 卡 radius 18、trend/achievement 卡 radius 20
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
                header
                streakHero
                statGrid
                trendCard
                achievementCard
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - 顶部招呼
    private var header: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("我的进度")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .tracking(-0.4)
                .foregroundStyle(Theme.Color.text)
            Text("已连续打卡 \(vm.streakDays) 天，继续保持")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    // MARK: - 连续打卡 Hero（设计稿：radius 20、padding 14、streak 圆 72、stroke 6）
    private var streakHero: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Theme.Color.primary.opacity(0.20), lineWidth: 6)
                    .frame(width: 72, height: 72)
                Circle()
                    .trim(from: 0, to: 0.78)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 72, height: 72)
                    .shadow(color: Theme.Color.primary.opacity(0.40), radius: 14, x: 0, y: 4)
                VStack(spacing: 0) {
                    Text("\(vm.streakDays)")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                    Text("天")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("连续打卡")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Color.text)
                Text("今日已练 \(vm.todayMinutes) 分钟，离目标还差 12 分钟")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.Color.muted)
                            .frame(height: 6)
                        Capsule().fill(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: w * 0.6, height: 6)
                    }
                }
                .frame(height: 6)
                .padding(.top, 4)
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
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
    }

    // MARK: - 统计卡 3 列（设计稿：radius 18、padding 12）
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
                    RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                        .fill(Theme.Color.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                        .stroke(Theme.Color.border, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
            }
        }
    }

    // MARK: - 趋势图（设计稿：radius 20、padding 14）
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
                        startPoint: .leading, endPoint: .trailing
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
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
    }

    // MARK: - 成就（设计稿：radius 20、padding 14、cell radius 12）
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
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
    }

    private func achievementCell(_ a: Achievement) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(a.unlocked
                          ? LinearGradient(
                              colors: [Theme.Color.primary, Theme.Color.primary2],
                              startPoint: .topLeading, endPoint: .bottomTrailing)
                          : LinearGradient(
                              colors: [Theme.Color.muted, Theme.Color.muted],
                              startPoint: .topLeading, endPoint: .bottomTrailing))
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
