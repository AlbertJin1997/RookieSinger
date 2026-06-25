import SwiftUI

/// 元音稳定度：5 个元音切换 + 共振腔波纹 + 持续时长
struct VowelPracticeView: View {
    private let vowels: [(symbol: String, name: String, color: [Color])] = [
        ("a", "啊 a", [Theme.Color.primary, Theme.Color.primary2]),
        ("e", "哎 e", [Theme.Color.warn,    Theme.Color.error]),
        ("i", "衣 i", [Color(red: 124/255, green: 58/255,  blue: 237/255),
                       Color(red: 168/255, green: 85/255,  blue: 247/255)]),
        ("o", "哦 o", [Color(red: 10/255,  green: 191/255, blue: 163/255),
                       Color(red: 14/255,  green: 165/255, blue: 233/255)]),
        ("u", "乌 u", [Color(red: 244/255, green: 63/255,  blue: 94/255),
                       Color(red: 251/255, green: 146/255, blue: 60/255)]),
    ]
    @State private var selectedIndex: Int = 0
    @State private var elapsed: Double = 0
    @State private var isRunning: Bool = false
    @State private var pulse: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 18) {
            // 中央共振腔
            ZStack {
                // 3 圈波纹
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [vowels[selectedIndex].color[0],
                                         vowels[selectedIndex].color[1]],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ).opacity(0.6 - Double(i) * 0.18),
                            lineWidth: 1.5
                        )
                        .frame(width: 160 + CGFloat(i) * 60 + (isRunning ? sin(pulse + Double(i)) * 18 : 0),
                               height: 160 + CGFloat(i) * 60 + (isRunning ? sin(pulse + Double(i)) * 18 : 0))
                        .opacity(isRunning ? 0.7 - Double(i) * 0.2 : 0.4)
                }
                // 中央元音大字符
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: vowels[selectedIndex].color,
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                        .frame(width: 130, height: 130)
                        .shadow(color: vowels[selectedIndex].color[0].opacity(0.45),
                                radius: 20, x: 0, y: 8)
                    Text(vowels[selectedIndex].symbol)
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
            .frame(height: 280)
            .animation(.easeInOut(duration: 0.3), value: selectedIndex)

            // 持续时长
            VStack(spacing: 6) {
                Text(String(format: "%.1fs", elapsed))
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.Color.text)
                Text("持续时长")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.Color.muted)
                            .frame(height: 6)
                        Capsule().fill(LinearGradient(
                            colors: vowels[selectedIndex].color,
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: w * CGFloat(min(elapsed / 10, 1)), height: 6)
                    }
                }
                .frame(height: 6)
                .padding(.top, 4)
            }
            .padding(14)
            .background(cardBg)

            // 元音选择
            HStack(spacing: 8) {
                ForEach(0..<vowels.count, id: \.self) { i in
                    Button {
                        withAnimation { selectedIndex = i }
                    } label: {
                        VStack(spacing: 2) {
                            Text(vowels[i].symbol)
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundStyle(i == selectedIndex ? .white : Theme.Color.text)
                            Text(vowels[i].name)
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(i == selectedIndex ? .white.opacity(0.85) : Theme.Color.sub)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(i == selectedIndex
                                      ? AnyShapeStyle(LinearGradient(
                                          colors: vowels[i].color,
                                          startPoint: .topLeading, endPoint: .bottomTrailing))
                                      : AnyShapeStyle(Theme.Color.muted))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // 提示
            HStack {
                Image(systemName: "info.circle")
                    .foregroundStyle(Theme.Color.primary)
                Text("保持元音稳定 10 秒以上，腔体共鸣越稳越好")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                Spacer()
            }
            .padding(12)
            .background(cardBg)

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    private var cardBg: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
            .fill(Theme.Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
    }

    private func bigButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    colors: [Theme.Color.primary, Theme.Color.primary2],
                    startPoint: .leading, endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
            )
            .shadow(color: Theme.Color.primary.opacity(0.35), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 定时器
    private func toggle() {
        if isRunning { stop() } else { start() }
    }
    private func start() {
        isRunning = true
        elapsed = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            elapsed += 0.05
            pulse += 0.08
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
