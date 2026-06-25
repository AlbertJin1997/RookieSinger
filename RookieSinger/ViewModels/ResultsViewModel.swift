import Foundation
import Observation
import SwiftUI

/// 演唱结果页 ViewModel：总分、等级、评语、分句成绩
@Observable
final class ResultsViewModel {
    var totalScore: Int
    var grade: String
    var comment: String
    var phraseScores: [PhraseScore]
    var durationSeconds: Int

    /// 成就徽章（按规则判断）—— 简单 mock
    var bonusBadges: [String] = []

    init(totalScore: Int = 88,
         phraseScores: [PhraseScore] = MockDataService.phraseScores,
         durationSeconds: Int = 165) {
        self.totalScore = totalScore
        self.phraseScores = phraseScores
        self.durationSeconds = durationSeconds
        (self.grade, self.comment) = Self.gradeAndComment(for: totalScore)
        if totalScore >= 90 { self.bonusBadges.append("🎯 单次满分挑战达成") }
        if totalScore >= 85 { self.bonusBadges.append("🔥 连续 7 天打卡") }
    }

    var bestPhrase: PhraseScore? {
        phraseScores.max(by: { $0.score < $1.score })
    }

    var weakestPhrase: PhraseScore? {
        phraseScores.min(by: { $0.score < $1.score })
    }

    var durationText: String {
        String(format: "%d:%02d", durationSeconds / 60, durationSeconds % 60)
    }

    /// 给 PitchComparison 用的紧凑曲线（高度小）
    func compactMelody(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).melody(tick: 0)
    }
    func compactUser(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).userPitch(tick: 0)
    }

    private static func gradeAndComment(for score: Int) -> (String, String) {
        switch score {
        case 90...: return ("S", "出色！音准和节奏都把握得很好")
        case 80..<90: return ("A", "表现优秀，部分细节还可以再打磨")
        case 70..<80: return ("B", "完成度不错，注意保持气息稳定")
        case 60..<70: return ("C", "继续加油，多练习会进步更快")
        default:    return ("D", "别灰心，从慢速开始练起吧")
        }
    }
}
