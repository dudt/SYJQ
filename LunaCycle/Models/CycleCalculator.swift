import Foundation

/// 智能自适应周期推算引擎 ("越用越准")
public struct CycleCalculator {
    public let logs: [PeriodLog]

    // 默认临床参考值
    public static let defaultCycleLength: Int = 28
    public static let defaultPeriodLength: Int = 5
    public static let defaultLutealLength: Int = 14

    public init(logs: [PeriodLog]) {
        // 按开始时间正序排列
        self.logs = logs.sorted(by: { $0.startDate < $1.startDate })
    }

    /// 算出的平均周期长度 (天)
    public var calculatedCycleLength: Int {
        guard logs.count >= 2 else { return Self.defaultCycleLength }
        
        var intervals: [Double] = []
        for i in 0..<(logs.count - 1) {
            let current = logs[i].startDate
            let next = logs[i + 1].startDate
            let days = Calendar.current.dateComponents([.day], from: current, to: next).day ?? 28
            if days >= 15 && days <= 60 { // 过滤异常离群值
                intervals.append(Double(days))
            }
        }
        
        guard !intervals.isEmpty else { return Self.defaultCycleLength }
        
        // 指数加权移动平均 (EMA) 算法：给近期数据更高权重
        var ema = intervals.first!
        let alpha = 0.4
        for val in intervals.dropFirst() {
            ema = alpha * val + (1 - alpha) * ema
        }
        
        return max(20, min(45, Int(round(ema))))
    }

    /// 算出的平均经期长度 (天)
    public var calculatedPeriodLength: Int {
        guard !logs.isEmpty else { return Self.defaultPeriodLength }
        let totalDays = logs.reduce(0) { $0 + $1.durationDays }
        let avg = Double(totalDays) / Double(logs.count)
        return max(2, min(10, Int(round(avg))))
    }

    /// 周期标准差与规律度分数 (0 - 100)
    public var regularityScore: Int {
        guard logs.count >= 3 else { return 85 } // 初始给默认分
        var intervals: [Double] = []
        for i in 0..<(logs.count - 1) {
            let days = Calendar.current.dateComponents([.day], from: logs[i].startDate, to: logs[i + 1].startDate).day ?? 28
            if days >= 15 && days <= 60 {
                intervals.append(Double(days))
            }
        }
        guard intervals.count >= 2 else { return 85 }
        
        let mean = intervals.reduce(0, +) / Double(intervals.count)
        let variance = intervals.reduce(0) { $0 + pow($1 - mean, 2) } / Double(intervals.count)
        let stdDev = sqrt(variance)
        
        // 标准差越小，规律度越高
        let score = 100 - Int(stdDev * 5)
        return max(40, min(100, score))
    }

    /// 模型的智能推算准确度评级 ("越用越准" 机制)
    public var accuracyRating: String {
        switch logs.count {
        case 0: return "基础模式 (使用临床默认)"
        case 1...2: return "校准中 (已收集 \(logs.count) 条数据)"
        case 3...5: return "高精度 (已收集 \(logs.count) 条数据)"
        default: return "极准智能模式 (基于 \(logs.count) 周期深度推算)"
        }
    }

    /// 推算指定日期所属的生理阶段
    public func getPhase(for targetDate: Date) -> CyclePhase {
        let target = Calendar.current.startOfDay(for: targetDate)

        // 1. 检查是否落在已记录的真实月经期内
        for log in logs {
            let start = Calendar.current.startOfDay(for: log.startDate)
            let end = Calendar.current.startOfDay(for: log.endDate)
            if target >= start && target <= end {
                return .menstrual
            }
        }

        // 如果没有记录，使用自适应推算逻辑
        guard let latestLog = logs.last else {
            // 没有历史记录时，以今天为基准简易推算
            return .none
        }

        let latestStart = Calendar.current.startOfDay(for: latestLog.startDate)
        let cycleLen = calculatedCycleLength
        let periodLen = calculatedPeriodLength
        let lutealLen = Self.defaultLutealLength

        // 判断 target 在 latestStart 之后多少天 (或跨多个周期)
        let dayDiff = Calendar.current.dateComponents([.day], from: latestStart, to: target).day ?? 0
        
        if dayDiff < 0 {
            // 目标日期在最早记录之前
            return .none
        }

        // 计算目标日期在所属推算周期中的第几天 (0-indexed)
        let cycleOffset = dayDiff % cycleLen

        // 经期窗口: [0, periodLen - 1]
        if cycleOffset < periodLen {
            if dayDiff < latestLog.durationDays {
                return .menstrual
            } else {
                return .predictedMenstrual
            }
        }

        // 排卵日: 周期倒数第 14 天
        let ovulationOffset = cycleLen - lutealLen
        
        // 排卵期 / 易孕期: 排卵日前 5 天到后 1 天
        let fertileStartOffset = max(periodLen, ovulationOffset - 5)
        let fertileEndOffset = min(cycleLen - 1, ovulationOffset + 1)

        if cycleOffset == ovulationOffset {
            return .ovulation
        } else if cycleOffset >= fertileStartOffset && cycleOffset <= fertileEndOffset {
            return .fertile
        } else if cycleOffset > periodLen && cycleOffset < fertileStartOffset {
            return .follicular // 排酸/恢复期
        } else if cycleOffset > fertileEndOffset {
            return .luteal // 黄体期
        }

        return .none
    }

    /// 预测未来的月经开始日期列表 (未来 months 个月)
    public func predictFuturePeriodStarts(count: Int = 6) -> [Date] {
        guard let baseDate = logs.last?.startDate else {
            return []
        }
        let cycleLen = calculatedCycleLength
        var results: [Date] = []
        var current = baseDate
        
        for _ in 1...count {
            if let nextDate = Calendar.current.date(byAdding: .day, value: cycleLen, to: current) {
                results.append(nextDate)
                current = nextDate
            }
        }
        return results
    }
}
