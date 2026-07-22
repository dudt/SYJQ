import SwiftUI
import UIKit

/// 生理周期阶段与受孕率说明图例视图 (无 Emoji)
public struct PhaseLegendView: View {
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("生理周期阶段图例与怀孕几率说明")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                        .padding(.bottom, 4)

                    ForEach(CyclePhase.allCases) { phase in
                        ModernCard {
                            HStack(alignment: .top, spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(phase.color.opacity(0.15))
                                        .frame(width: 44, height: 44)

                                    Image(systemName: phase.sfSymbol)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(phase.color)
                                }

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(phase.name)
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.primary)

                                        Spacer()

                                        Text(phase.pregnancyProbabilityText)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(phase.color)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(phase.color.opacity(0.1))
                                            .cornerRadius(6)
                                    }

                                    Text(phase.summaryDescription)
                                        .font(.system(size: 13, weight: .regular))
                                        .foregroundColor(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("阶段图例指南")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}
