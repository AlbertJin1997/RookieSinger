import Foundation
import SwiftUI
import Observation

@Observable
final class ToolsViewModel {
    let tools: [ToolItem] = MockDataService.tools
    let metronome = ToolItem(
        id: "metronome",
        name: "节拍器",
        desc: "节奏训练，自由调速",
        time: "约2分钟",
        symbol: "metronome",
        gradColors: [Color(red: 124/255, green: 58/255,  blue: 237/255),
                     Color(red: 168/255, green: 85/255,  blue: 247/255)]
    )
}
