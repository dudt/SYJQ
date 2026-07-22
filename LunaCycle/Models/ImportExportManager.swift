import Foundation
import SwiftData

/// 历史数据导入与导出管理器
public struct ImportExportManager {
    /// 转换预定义数据结构用于 CSV / JSON 导出
    public struct ExportableLog: Codable {
        public let startDate: String
        public let endDate: String
        public let flowRate: Int
        public let crampsSeverity: Int
        public let bbt: Double
        public let symptoms: String
        public let notes: String
    }

    /// 将所有 PeriodLog 导出为 CSV 文本
    public static func exportToCSV(logs: [PeriodLog]) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        var csvString = "StartDate,EndDate,FlowRate,Cramps,BBT,Symptoms,Notes\n"
        for log in logs {
            let start = formatter.string(from: log.startDate)
            let end = formatter.string(from: log.endDate)
            let line = "\"\(start)\",\"\(end)\",\(log.flowRateRaw),\(log.crampsSeverityRaw),\(log.bbtTemperature),\"\(log.symptomsJoined)\",\"\(log.notes)\"\n"
            csvString.append(line)
        }
        return csvString
    }

    /// 解析 CSV 或文本并批量注入 PeriodLog
    public static func parseCSVAndImport(csvText: String, context: ModelContext) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let lines = csvText.components(separatedBy: .newlines)
        var count = 0

        for (index, line) in lines.enumerated() {
            if index == 0 && line.contains("StartDate") { continue } // Skip header
            let cleanLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanLine.isEmpty else { continue }

            let components = cleanLine.components(separatedBy: ",")
            if components.count >= 2 {
                let startStr = components[0].replacingOccurrences(of: "\"", with: "").trimmingCharacters(in: .whitespaces)
                let endStr = components[1].replacingOccurrences(of: "\"", with: "").trimmingCharacters(in: .whitespaces)

                if let start = formatter.date(from: startStr),
                   let end = formatter.date(from: endStr) {
                    let flow = components.count > 2 ? (Int(components[2]) ?? 2) : 2
                    let cramps = components.count > 3 ? (Int(components[3]) ?? 0) : 0
                    let bbt = components.count > 4 ? (Double(components[4]) ?? 36.5) : 36.5
                    let symptoms = components.count > 5 ? components[5].replacingOccurrences(of: "\"", with: "") : ""
                    let notes = components.count > 6 ? components[6].replacingOccurrences(of: "\"", with: "") : ""

                    let log = PeriodLog(
                        startDate: start,
                        endDate: end,
                        flowRateRaw: flow,
                        crampsSeverityRaw: cramps,
                        bbtTemperature: bbt,
                        symptomsJoined: symptoms,
                        notes: notes
                    )
                    context.insert(log)
                    count += 1
                }
            }
        }
        return count
    }

    /// 生成默认的真实演示历史数据 (供快速测试)
    public static func injectSampleHistory(context: ModelContext) {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let today = Date()
        
        // 生成过去 4 个周期的真实模拟记录 (例如每隔 28 天)
        let sampleDates: [(startOffset: Int, duration: Int, flow: Int, cramps: Int)] = [
            (-112, 5, 2, 1),
            (-84, 5, 3, 2),
            (-56, 6, 2, 1),
            (-28, 5, 2, 0)
        ]

        for item in sampleDates {
            if let start = calendar.date(byAdding: .day, value: item.startOffset, to: today),
               let end = calendar.date(byAdding: .day, value: item.startOffset + item.duration - 1, to: today) {
                let log = PeriodLog(
                    startDate: start,
                    endDate: end,
                    flowRateRaw: item.flow,
                    crampsSeverityRaw: item.cramps,
                    bbtTemperature: 36.5 + Double.random(in: 0.1...0.4),
                    symptomsJoined: "腰酸,胸胀,轻微疲劳",
                    notes: "历史导入样例记录"
                )
                context.insert(log)
            }
        }
    }
}
