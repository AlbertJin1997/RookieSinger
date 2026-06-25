import SwiftUI

/// "曲库" Tab —— 搜索框 + 难度/风格 chips + 2 列歌单
/// 对位设计稿 LibraryTab：search radius 14/11/14、chip radius 9、card radius 20、cover height 100、grid gap 13
struct LibraryView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var vm = LibraryViewModel()
    @State private var searchText: String = ""

    private let columns = [
        GridItem(.flexible(), spacing: 13),
        GridItem(.flexible(), spacing: 13),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                header
                searchBar
                chipRow(vm.difficulties, selected: $vm.difficultyFilter)
                chipRow(vm.genres,       selected: $vm.genreFilter)
                LazyVGrid(columns: columns, spacing: 13) {
                    ForEach(vm.filteredSongs) { song in
                        songCard(song)
                    }
                }
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - Header
    private var header: some View {
        Text("曲库")
            .font(.system(size: 24, weight: .heavy, design: .rounded))
            .tracking(-0.4)
            .foregroundStyle(Theme.Color.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
    }

    // MARK: - 搜索框（设计稿：radius 14、padding 11/14、icon 15）
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
            Text("搜索歌曲、艺人...")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Theme.Color.sub)
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.search, style: .continuous)
                .fill(Theme.Color.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.search, style: .continuous)
                .stroke(Theme.Color.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    // MARK: - Chips（设计稿：radius 9、padding 6/14、选中态橙渐变 + 投影）
    private func chipBackground(selected: Bool) -> AnyShapeStyle {
        if selected {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Theme.Color.primary, Theme.Color.primary2],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
        } else {
            return AnyShapeStyle(Theme.Color.card)
        }
    }

    @ViewBuilder
    private func chipRow(_ items: [String], selected: Binding<String>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(items, id: \.self) { item in
                    Button {
                        selected.wrappedValue = item
                    } label: {
                        Text(item)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(selected.wrappedValue == item ? .white : Theme.Color.sub)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(
                                chipBackground(selected: selected.wrappedValue == item),
                                in: RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
                                    .stroke(selected.wrappedValue == item ? .clear : Theme.Color.border, lineWidth: 1)
                            )
                            .shadow(
                                color: selected.wrappedValue == item
                                    ? Theme.Color.primary.opacity(0.35)
                                    : .black.opacity(0.03),
                                radius: selected.wrappedValue == item ? 10 : 4,
                                x: 0, y: selected.wrappedValue == item ? 4 : 1
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 2)
        }
    }

    // MARK: - 歌单卡片（设计稿：radius 20、cover height 100、info padding 11/12/13）
    private func songCard(_ song: Song) -> some View {
        Button {
            env.startSinging(song)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // 封面：高度 100，圆角由外层 clipShape 统一裁出（顶部 20）
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(
                        colors: song.gradColors,
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .frame(height: 100)
                    // ♪ 装饰音符（右上角）
                    Image(systemName: "music.note")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white.opacity(0.22))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(12)

                    if let s = song.bestScore {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                            Text("\(s)")
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.black.opacity(0.35))
                        )
                        .padding(8)
                    }
                }
                .frame(height: 100)
                .clipped()

                // 信息
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                        .lineLimit(1)
                    Text(song.artist)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                        .lineLimit(1)
                        .padding(.top, 0)
                }
                .padding(.top, 11)
                .padding(.horizontal, 12)

                HStack {
                    DiffBadge(level: song.difficulty)
                    Spacer()
                    Text("\(song.duration) · \(song.bpm) BPM")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                }
                .padding(.top, 9)
                .padding(.horizontal, 12)
                .padding(.bottom, 13)
            }
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
