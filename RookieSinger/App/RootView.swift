import SwiftUI

/// 根视图。负责 Tab 内容、跟唱页、结果页之间的导航与转场。
/// 视图层只读取 AppEnvironment，不直接修改业务状态以外的 UI 状态。
struct RootView: View {
    @Environment(AppEnvironment.self) private var env

    var body: some View {
        ZStack {
            // 主界面
            MainView()
                .opacity(env.singingSession == nil ? 1 : 0)

            // 跟唱页 / 结果页（互斥显示）
            if let session = env.singingSession {
                if env.showingResults {
                    ResultsView(session: session)
                        .transition(.opacity)
                } else {
                    SingingView(session: session)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85),
                   value: env.singingSession)
        .animation(.easeInOut(duration: 0.3), value: env.showingResults)
    }
}

struct MainView: View {
    @Environment(AppEnvironment.self) private var env

    var body: some View {
        @Bindable var env = env
        ZStack(alignment: .bottom) {
            Group {
                switch env.tab {
                case .training: TrainingView()
                case .library:  LibraryView()
                case .tools:    ToolsView()
                case .progress: ProgressView()
                case .profile:  ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            AppTabBar(active: $env.tab)
        }
        .background(Theme.Color.bg)
    }
}
