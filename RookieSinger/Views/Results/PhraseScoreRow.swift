import SwiftUI

/// 分句成绩行
struct PhraseScoreRow: View {
    let phrase: PhraseScore

    var body: some View {
        HStack(spacing: 12) {
            Text(phrase.text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.95))
                .frame(width: 78, alignment: .leading)
            // 进度条
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 6)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [scoreColor.opacity(0.85), scoreColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: max(4, w * CGFloat(phrase.score) / 100.0),
                               height: 6)
                }
            }
            .frame(height: 6)
            VStack(alignment: .trailing, spacing: 1) {
                Text("\(phrase.score)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)
                Text(phrase.note)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }
            .frame(width: 88, alignment: .trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 6, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card - 6, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }

    private var scoreColor: Color {
        switch phrase.score {
        case 85...:  Theme.Color.accent
        case 70..<85: Theme.Color.warn
        default:     Theme.Color.error
        }
    }
}
