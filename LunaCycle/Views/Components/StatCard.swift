import SwiftUI

/// 统计指标数据卡片
public struct StatCard: View {
    public let title: String
    public let value: String
    public let subtitle: String
    public let sfSymbol: String
    public let accentColor: Color

    public var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: sfSymbol)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(accentColor)
                    
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }

                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
