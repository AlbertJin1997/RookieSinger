import Foundation

enum Difficulty: String, CaseIterable, Hashable, Codable {
    case newbie       = "新手"
    case intermediate = "进阶"
    case advanced     = "高阶"
}
