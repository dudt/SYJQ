import SwiftUI
import SwiftData
import UIKit

/// 辅助识别日历单元格数据的哈希实体
public struct CalendarDayItem: Identifiable, Hashable {
    public let id: Int
    public let date: Date?

    public init(id: Int, date: Date?) {
        self.id = id
        self.date = date
    }
}

/// 交互式生理期全景日历视图
public struct CustomCalendarView: View {
    @Query(sort: \PeriodLog.startDate, order: .forward) private var periodLogs: [PeriodLog]
    @Environment(\.modelContext) private var modelContext

    @State private var currentMonth: Date = Date()
    @State private var selectedDate: Date = Date()
    @State private var showLogSheet: Bool = false
    @State private var showLegendSheet: Bool = false
    @State private var showBatchImport: Bool = false

    private var calculator: CycleCalculator {
        CycleCalculator(logs: periodLogs)
    }

    private var selectedPhase: CyclePhase {
        calculator.getPhase(for: selectedDate)
    }

    private var todayPhase: CyclePhase {
        calculator.getPhase(for: Date())
    }

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // 1. 顶部当前状态与受孕率总结卡片
                    todayHeaderCard

                    // 2. 月份切换与阶段指南入口
                    monthHeaderControl

                    // 3. 日历网格主体 (日 - 六)
                    calendarGrid

                    // 4. 所选日期详情与受孕几率透视卡片
                    selectedDateDetailCard

                    // 5. 快速操作按钮组
                    actionButtonsGroup
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("LunaCycle")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showBatchImport = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.down")
                            Text("导入历史")
                        }
                        .font(.system(size: 14, weight: .medium))
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showLegendSheet = true }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
            }
            .sheet(isPresented: $showLogSheet) {
                PeriodLogSheet(initialDate: selectedDate)
            }
            .sheet(isPresented: $showLegendSheet) {
                PhaseLegendView()
            }
            .sheet(isPresented: $showBatchImport) {
                BatchImportView()
            }
        }
    }

    // MARK: - Subviews

    /// 顶部今天生理阶段与受孕率透视
    private var todayHeaderCard: some View {
        ModernCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(todayPhase.color.opacity(0.18))
                        .frame(width: 56, height: 56)

                    Image(systemName: todayPhase.sfSymbol)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(todayPhase.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("今日状态：\(todayPhase.name)")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.primary)

                        Spacer()

                        Text(calculator.accuracyRating)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }

                    Text(todayPhase.pregnancyProbabilityText)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(todayPhase.color)

                    Text(todayPhase.summaryDescription)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
        }
    }

    /// 月份导航栏
    private var monthHeaderControl: some View {
        HStack {
            Button(action: { changeMonth(by: -1) }) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(monthYearFormatter.string(from: currentMonth))
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.primary)

            Spacer()

            Button(action: { changeMonth(by: 1) }) {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 8)
    }

    /// 7x6 日历网格
    private var calendarGrid: some View {
        VStack(spacing: 8) {
            // 星期表头
            HStack(spacing: 0) {
                ForEach(["日", "一", "二", "三", "四", "五", "六"], id: \.self) { weekday in
                    Text(weekday)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(weekday == "日" || weekday == "六" ? .secondary : .primary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)

            // 日期单元格
            let days = daysInMonth(for: currentMonth)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(days) { item in
                    if let date = item.date {
                        dateCell(for: date)
                    } else {
                        Color.clear
                            .frame(height: 48)
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
    }

    /// 单个日期单元格
    @ViewBuilder
    private func dateCell(for date: Date) -> some View {
        let phase = calculator.getPhase(for: date)
        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
        let isToday = Calendar.current.isDateInToday(date)
        let dayNum = Calendar.current.component(.day, from: date)

        Button(action: { selectedDate = date }) {
            VStack(spacing: 3) {
                Text("\(dayNum)")
                    .font(.system(size: 14, weight: isSelected || isToday ? .bold : .medium, design: .rounded))
                    .foregroundColor(isSelected ? .white : (isToday ? phase.color : .primary))

                if phase != .none {
                    Image(systemName: phase.sfSymbol)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isSelected ? .white : phase.color)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(height: 46)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(phase.color)
                            .shadow(color: phase.color.opacity(0.4), radius: 4, x: 0, y: 2)
                    } else if phase != .none {
                        Circle()
                            .fill(phase.color.opacity(0.16))
                    }

                    if isToday && !isSelected {
                        Circle()
                            .stroke(phase.color, lineWidth: 1.5)
                    }
                }
            )
        }
    }

    /// 所选中日期的详细信息透视卡片
    private var selectedDateDetailCard: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(fullDateFormatter.string(from: selectedDate))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)

                    Spacer()

                    PhaseBadge(phase: selectedPhase, showFertility: true)
                }

                Divider()

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("受孕率评估")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(selectedPhase.pregnancyProbabilityText)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(selectedPhase.color)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("阶段建议")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(selectedPhase.fertilityRating == .peak ? "受孕黄金窗口期" : "注意生活保暖规律")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.primary)
                    }
                }

                if let existingLog = periodLogs.first(where: {
                    Calendar.current.isDate(selectedDate, inSameDayAs: $0.startDate) ||
                    (selectedDate >= $0.startDate && selectedDate <= $0.endDate)
                }) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("已记录数据：\(existingLog.flowRateText)流量 • \(existingLog.crampsText)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)

                        if !existingLog.symptomsJoined.isEmpty {
                            Text("症状：\(existingLog.symptomsJoined)")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(8)
                    .background(Color.primary.opacity(0.04))
                    .cornerRadius(8)
                }
            }
        }
    }

    /// 底部长条按钮
    private var actionButtonsGroup: some View {
        Button(action: { showLogSheet = true }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 18, weight: .bold))
                Text("记录 / 修改当前月经期 (选择几号到几号)")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selectedPhase.color)
                    .shadow(color: selectedPhase.color.opacity(0.3), radius: 8, x: 0, y: 4)
            )
        }
    }

    // MARK: - Helper Methods

    private func changeMonth(by value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    private func daysInMonth(for date: Date) -> [CalendarDayItem] {
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: date),
              let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) else {
            return []
        }

        let weekday = calendar.component(.weekday, from: firstDayOfMonth) - 1 // 0: Sunday
        let numberOfDays = calendar.range(of: .day, in: .month, for: date)?.count ?? 30

        var items: [CalendarDayItem] = []
        var index = 0

        for _ in 0..<weekday {
            items.append(CalendarDayItem(id: index, date: nil))
            index += 1
        }

        for day in 0..<numberOfDays {
            if let dayDate = calendar.date(byAdding: .day, value: day, to: firstDayOfMonth) {
                items.append(CalendarDayItem(id: index, date: dayDate))
                index += 1
            }
        }

        while items.count % 7 != 0 {
            items.append(CalendarDayItem(id: index, date: nil))
            index += 1
        }

        return items
    }

    private var monthYearFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年 MM月"
        return formatter
    }

    private var fullDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        return formatter
    }
}
