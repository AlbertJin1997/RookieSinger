import Foundation

struct Achievement: Identifiable, Hashable {
    let id: Int
    let name: String
    let desc: String
    let emoji: String
    let unlocked: Bool
}

struct TrendPoint: Identifiable, Hashable {
    let id: Int
    let day: String
    let score: Int
}
