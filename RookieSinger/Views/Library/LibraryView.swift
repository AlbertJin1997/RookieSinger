import SwiftUI

/// "曲库" Tab —— 难度/风格筛选 + 2 列歌单
struct LibraryView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var vm = LibraryViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                header
                filterRow(vm.difficulties, selected: $vm.difficultyFilter)
                filterRow(vm.genres,       selected: $vm.genreFilter)
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(vm.filteredSongs) { song in
                        songCard(song)
                    }
                }
                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .background(Theme.Color.bg)
    }

    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("曲库")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.Color.text)
            Text("选一首喜欢的，开始你的演唱")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.Color.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 筛选条
    private func filterRow(_ items: [String], selected: Binding<String>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    Button {
                        selected.wrappedValue = item
                    } label: {
                        Text(item)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(selected.wrappedValue == item ? .white : Theme.Color.text)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(selected.wrappedValue == item
                                          ? AnyShapeStyle(LinearGradient(
                                              colors: [Theme.Color.primary, Theme.Color.primary2],
                                              startPoint: .leading,
                                              endPoint: .trailing))
                                          : AnyShapeStyle(Theme.Color.card))
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(selected.wrappedValue == item ? .clear : Theme.Color.border,
                                            lineWidth: 0.6)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 歌单卡片
    private func songCard(_ song: Song) -> some View {
        Button {
            env.startSinging(song)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // 封面
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: Theme.Radius.card - 4, style: .continuous)
                        .fill(LinearGradient(
                            colors: song.gradColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(height: 130)
                        .overlay(
                            Image(systemName: "music.note")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundStyle(.white.opacity(0.85))
                        )
                    DiffBadge(level: song.difficulty)
                        .padding(8)
                }

                // 信息
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                        .lineLimit(1)
                    Text(song.artist)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.Color.sub)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 9, weight: .semibold))
                        Text(song.duration)
                            .font(.system(size: 10, weight: .medium))
                        Text("·")
                        Text("\(song.bpm) BPM")
                            .font(.system(size: 10, weight: .medium))
                        Spacer()
                        if let s = song.bestScore {
                            HStack(spacing: 2) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Theme.Color.warn)
                                Text("\(s)")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(Theme.Color.warn)
                            }
                        }
                    }
                    .foregroundStyle(Theme.Color.sub)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
            }
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .fill(Theme.Color.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}
