import SwiftUI

/// 生理周期阶段定义
public enum CyclePhase: String, Codable, CaseIterable, Identifiable {
    case menstrual          // 月经期
    case predictedMenstrual // 预测经期
    case follicular         // 排酸/恢复期 (卵泡期)
    case fertile            // 排卵期 / 易孕期
    case ovulation          // 排卵日
    case luteal             // 黄体期
    case none               // 平稳/安全期

    public var id: String { rawValue }

    /// 阶段中文名称
    public var name: String {
        switch self {
        case .menstrual:          return "月经期"
        case .predictedMenstrual: return "预测经期"
        case .follicular:         return "排酸/恢复期"
        case .fertile:            return "易孕期"
        case .ovulation:          return "排卵日"
        case .luteal:             return "黄体期"
        case .none:               return "平稳期"
        }
    }

    /// SF Symbol 矢量图标（严格遵循无 Emoji 规范）
    public var sfSymbol: String {
        switch self {
        case .menstrual:          return "drop.fill"
        case .predictedMenstrual: return "calendar.badge.clock"
        case .follicular:         return "leaf.fill"
        case .fertile:            return "oval.portrait.fill"
        case .ovulation:          return "sparkles"
        case .luteal:             return "sun.max.fill"
        case .none:               return "shield.fill"
        }
    }

    /// 主题调色盘 (SwiftUI Color)
    public var color: Color {
        switch self {
        case .menstrual:          return Color(red: 0.90, green: 0.35, blue: 0.40) // 玫瑰珊瑚红
        case .predictedMenstrual: return Color(red: 0.90, green: 0.35, blue: 0.40).opacity(0.6) // 虚线预测红
        case .follicular:         return Color(red: 0.20, green: 0.66, blue: 0.40) // 薄荷翡翠绿
        case .fertile:            return Color(red: 0.65, green: 0.41, blue: 0.74) // 阿麦斯紫
        case .ovulation:          return Color(red: 0.55, green: 0.27, blue: 0.68) // 璀璨耀紫
        case .luteal:             return Color(red: 0.95, green: 0.61, blue: 0.07) // 暖金琥珀
        case .none:               return Color(red: 0.50, green: 0.55, blue: 0.65) // 雅致石灰
        }
    }

    /// 怀孕几率文本描述
    public var pregnancyProbabilityText: String {
        switch self {
        case .menstrual:          return "怀孕几率：极低 (< 1%)"
        case .predictedMenstrual: return "怀孕几率：极低 (< 1%)"
        case .follicular:         return "怀孕几率：较低 (约 2% ~ 5%)"
        case .fertile:            return "怀孕几率：高 (约 15% ~ 28%)"
        case .ovulation:          return "怀孕几率：极高/峰值 (约 33%)"
        case .luteal:             return "怀孕几率：极低 (< 1%)"
        case .none:               return "怀孕几率：较低 (< 3%)"
        }
    }

    /// 怀孕几率评级
    public enum FertilityRating: String {
        case veryLow = "极低"
        case low = "较低"
        case high = "高"
        case peak = "峰值"
    }

    public var fertilityRating: FertilityRating {
        switch self {
        case .menstrual, .predictedMenstrual, .luteal: return .veryLow
        case .follicular, .none:                       return .low
        case .fertile:                                 return .high
        case .ovulation:                               return .peak
        }
    }

    /// 阶段功能/身体状态简述
    public var summaryDescription: String {
        switch self {
        case .menstrual:          return "子宫内膜脱落期，宜保暖休息，减少剧烈运动。"
        case .follicular:         return "雌激素逐渐升高，身体代谢加快，适合轻度拉伸与排酸恢复。"
        case .fertile:            return "卵泡成熟期，受孕概率显著上升，体温可能略有波动。"
        case .ovulation:          return "成熟卵子排出，受孕成功率达到全周期最高点。"
        case .luteal:             return "黄体素占据主导，体温略升，注意调节情绪与睡眠。"
        case .predictedMenstrual: return "基于历史数据自适应推算的下一个预计行经窗口。"
        case .none:               return "生理指标平稳，属于低受孕风险时段。"
        }
    }
}
