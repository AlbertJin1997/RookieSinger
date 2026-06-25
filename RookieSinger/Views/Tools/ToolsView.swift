import SwiftUI

/// "工具" Tab —— 训练工具 2 列网格。点击进入对应练习页。
/// 对位设计稿 ToolsTab：gap 14、大节拍器 card radius 20、小卡 radius 18
struct ToolsView: View {
    @State private var vm = ToolsViewModel()
    @State private var selectedTool: ToolItem?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                header
                Button { selectedTool = vm.metronome } label: {
                    metronomeCard
                }
                .buttonStyle(.plain)
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(vm.tools) { tool in
                        Button { selectedTool = tool } label: {
                            toolCard(tool)
                        }
                        .buttonStyle(.plain)
                    }
                }
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(Theme.Color.bg)
        .fullScreenCover(item: $selectedTool) { tool in
            ToolPracticeView(tool: tool) { selectedTool = nil }
        }
    }

    private var header: some View {
        Text("训练工具")
            .font(.system(size: 24, weight: .heavy, design: .rounded))
            .tracking(-0.4)
            .foregroundStyle(Theme.Color.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
            .padding(.bottom, 2)
    }

    // MARK: - 节拍器大卡（设计稿：radius 20、padding 14、icon 56、time 为蓝色高亮）
    private var metronomeCard: some View {
        HStack(spacing: 14) {
            GradIcon(gradColors: vm.metronome.gradColors,
                     symbol: vm.metronome.symbol, size: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.metronome.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.Color.text)
                Text(vm.metronome.desc)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                Text(vm.metronome.time)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.Color.accent)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.Color.sub)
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

    // MARK: - 工具卡片（设计稿：radius 18、padding 14、icon 48）
    private func toolCard(_ tool: ToolItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            GradIcon(gradColors: tool.gradColors, symbol: tool.symbol, size: 48)
            Text(tool.name)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.Color.text)
            Text(tool.desc)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 9, weight: .semibold))
                Text(tool.time)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.accent)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.cardSm, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 3)
    }
}
