import Foundation
import SwiftUI

struct Song: Identifiable, Hashable {
    let id: Int
    let title: String
    let artist: String
    let difficulty: Difficulty
    let duration: String       // "4:32"
    let bpm: Int
    let bestScore: Int?        // 最佳分，未唱过为 nil
    let gradColors: [Color]    // 封面的双色渐变
}

struct PhraseScore: Identifiable, Hashable {
    let id: Int
    let text: String
    let score: Int
    let note: String
}
