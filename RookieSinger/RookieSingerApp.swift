import SwiftUI

@main
struct RookieSingerApp: App {
    @State private var env = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(env)
                .preferredColorScheme(.light)
        }
    }
}
