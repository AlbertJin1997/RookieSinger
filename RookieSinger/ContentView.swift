import SwiftUI

/// 入口仅作为 RootView 的占位壳，便于 Xcode 模板识别。
/// 实际界面由 RookieSingerApp -> RootView 接管。
struct ContentView: View {
    var body: some View {
        RootView()
            .environment(AppEnvironment())
    }
}

#Preview {
    ContentView()
}
