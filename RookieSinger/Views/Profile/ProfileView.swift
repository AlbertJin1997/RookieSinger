import SwiftUI

/// "我的" Tab —— 个人信息 + 等级 + 设置菜单
/// 对位设计稿 ProfileTab：所有卡 radius 20、菜单卡统一容器
struct ProfileView: View {
    @State private var vm = ProfileViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                userCard
                levelCard
                statsRow
                menuCard
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - 用户卡（设计稿：radius 20、padding 14、avatar 64x64 radius 32）
    private var userCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 64, height: 64)
                    .shadow(color: Theme.Color.primary.opacity(0.40), radius: 14, x: 0, y: 4)
                Text(vm.avatarInitial)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.userName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                HStack(spacing: 4) {
                    Image(systemName: "music.mic")
                        .font(.system(size: 11, weight: .semibold))
                    Text("音域 \(vm.vocalRange)")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Theme.Color.primary)
                Text("练习天数 \(vm.totalDays) 天")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
            }
            Spacer()
            Button {} label: {
                Image(systemName: "pencil")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.Color.sub)
                    .frame(width: 34, height: 34)
                    .background(
                        Circle().fill(Theme.Color.muted)
                    )
            }
            .buttonStyle(.plain)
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

    // MARK: - 等级卡（设计稿：radius 20、padding 14）
    private var levelCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lv.\(vm.level) · \(vm.levelTitle)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                    Text("距离 Lv.\(vm.level + 1) 还差 \(Int((1 - vm.nextLevelProgress) * 100)) 分")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                Spacer()
                Text("\(Int(vm.nextLevelProgress * 100))%")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.Color.primary)
            }
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.Color.muted)
                        .frame(height: 8)
                    Capsule().fill(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: w * CGFloat(vm.nextLevelProgress), height: 8)
                }
            }
            .frame(height: 8)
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

    // MARK: - 统计行（设计稿：整卡 radius 20、单卡无背景、间距 0.5 分隔线）
    private var statsRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(vm.stats.enumerated()), id: \.element.id) { idx, s in
                VStack(spacing: 4) {
                    Text(s.value)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                    Text(s.label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                if idx < vm.stats.count - 1 {
                    Rectangle()
                        .fill(Theme.Color.border)
                        .frame(width: 0.5, height: 30)
                }
            }
        }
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

    // MARK: - 菜单卡（设计稿：整卡 radius 20、内部 row gap 0、行间分隔线）
    private var menuCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(vm.menuItems.enumerated()), id: \.element.id) { idx, item in
                menuRow(item)
                if idx < vm.menuItems.count - 1 {
                    Divider().padding(.leading, 60)
                }
            }
        }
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

    private func menuRow(_ item: ProfileMenuItem) -> some View {
        Button {} label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 36, height: 36)
                    Image(systemName: item.symbol)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.Color.text)
                    Text(item.subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.Color.sub)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
