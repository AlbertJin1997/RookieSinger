import Foundation
import Observation

@Observable
final class LibraryViewModel {
    var difficultyFilter: String = "全部"
    var genreFilter: String = "全部"

    let difficulties = ["全部", "新手", "进阶", "高阶"]
    let genres = ["全部", "流行", "民谣", "R&B", "摇滚"]

    let allSongs: [Song] = MockDataService.songs

    var filteredSongs: [Song] {
        guard difficultyFilter != "全部" else { return allSongs }
        return allSongs.filter { $0.difficulty.rawValue == difficultyFilter }
    }
}
