import Foundation

/// 演唱模式：耳机（完整音准 + 耳返） / 外放（相对音准、伴奏降音量）
enum SingingMode: String, CaseIterable, Identifiable, Hashable {
    case earphone, speaker
    var id: String { rawValue }
    var label: String { self == .earphone ? "耳机" : "外放" }
    var emoji: String { self == .earphone ? "🎧" : "🔊" }
    var tipWhenSwitchingTo: String {
        switch self {
        case .earphone: "耳机模式下，可获得完整音准和耳返体验"
        case .speaker:  "外放模式下，伴奏音量会自动降低，音准评估改为相对音准"
        }
    }
}
