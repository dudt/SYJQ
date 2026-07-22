import Foundation
import SwiftData

@Model
public final class PeriodLog {
    public var id: UUID = UUID()
    public var startDate: Date = Date()
    public var endDate: Date = Date()
    public var flowRateRaw: Int = 2
    public var crampsSeverityRaw: Int = 0
    public var bbtTemperature: Double = 36.5
    public var symptomsJoined: String = ""
    public var notes: String = ""
    public var createdAt: Date = Date()

    public init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date,
        flowRateRaw: Int = 2,
        crampsSeverityRaw: Int = 0,
        bbtTemperature: Double = 36.5,
        symptomsJoined: String = "",
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.startDate = Calendar.current.startOfDay(for: startDate)
        self.endDate = Calendar.current.startOfDay(for: endDate)
        self.flowRateRaw = flowRateRaw
        self.crampsSeverityRaw = crampsSeverityRaw
        self.bbtTemperature = bbtTemperature
        self.symptomsJoined = symptomsJoined
        self.notes = notes
        self.createdAt = createdAt
    }

    /// 行经持续天数
    public var durationDays: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: endDate)
        return max(1, (components.day ?? 0) + 1)
    }

    /// 流量文本描述
    public var flowRateText: String {
        switch flowRateRaw {
        case 0: return "点滴 (极少)"
        case 1: return "少量"
        case 2: return "适中"
        case 3: return "较多"
        default: return "适中"
        }
    }

    /// 痛经程度文本描述
    public var crampsText: String {
        switch crampsSeverityRaw {
        case 0: return "无痛感"
        case 1: return "轻微酸胀"
        case 2: return "中度阵痛"
        case 3: return "剧烈不适"
        default: return "无痛感"
        }
    }

    /// 症状列表数组
    public var symptomsList: [String] {
        guard !symptomsJoined.isEmpty else { return [] }
        return symptomsJoined.components(separatedBy: ",")
    }
}
