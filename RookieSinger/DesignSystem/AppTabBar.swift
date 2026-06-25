import SwiftUI

/// 底部 5 Tab 栏。圆角方形高亮 + 文字标签，模拟 Figma Make 中的 TabBar。
struct AppTabBar: View {
    @Binding var active: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                TabBarItem(tab: tab, isActive: tab == active) {
                    active = tab
                }
            }
        }
        .padding(.top, 10)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Theme.Color.border)
                        .frame(height: 0.5)
                }
        )
    }
}

private struct TabBarItem: View {
    let tab: AppTab
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                ZStack {
                    if isActive {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(LinearGradient(
                                colors: [Theme.Color.primary, Theme.Color.primary2],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 34, height: 34)
                            .shadow(color: Theme.Color.primary.opacity(0.32),
                                    radius: 14, x: 0, y: 4)
                    }
                    Image(systemName: tab.symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(isActive ? .white : Theme.Color.sub)
                }
                Text(tab.label)
                    .font(.system(size: 10, weight: isActive ? .bold : .regular))
                    .foregroundStyle(isActive ? Theme.Color.primary : Theme.Color.sub)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.2), value: isActive)
    }
}
