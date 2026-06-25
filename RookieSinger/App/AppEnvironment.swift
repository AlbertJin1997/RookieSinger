import SwiftUI
import Observation

/// 全局应用状态（路由 + 跨页面状态）。
/// MVVM 中这层是 App 级的 ViewModel。
@Observable
final class AppEnvironment {
    var tab: AppTab = .training
    var singingSession: SingingSession?
    var showingResults: Bool = false

    func startSinging(_ song: Song) {
        singingSession = SingingSession(song: song)
        showingResults = false
    }

    func finishSinging() {
        showingResults = true
    }

    func endSinging() {
        singingSession = nil
        showingResults = false
    }
}

/// 跟唱会话（属于 App 层的状态，但本身是一个 Model）
struct SingingSession: Identifiable, Hashable {
    let id: UUID = UUID()
    let song: Song
    let startedAt: Date = .init()
}
