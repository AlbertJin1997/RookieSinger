import Foundation
import SwiftUI

struct ToolItem: Identifiable, Hashable {
    let id: String
    let name: String
    let desc: String
    let time: String
    let symbol: String
    let gradColors: [Color]
}
