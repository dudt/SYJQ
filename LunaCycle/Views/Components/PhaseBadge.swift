import SwiftUI

/// 生理阶段胶囊图章组件 (严格无 Emoji，使用 SF Symbols)
public struct PhaseBadge: View {
    public let phase: CyclePhase
    public var showFertility: Bool = false

    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: phase.sfSymbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(phase.color)

            Text(phase.name)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(phase.color)

            if showFertility {
                Text("• \(phase.fertilityRating.rawValue)受孕率")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(phase.color.opacity(0.85))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(phase.color.opacity(0.12))
                .overlay(
                    Capsule()
                        .stroke(phase.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}
