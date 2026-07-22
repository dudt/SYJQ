import SwiftUI
import SwiftData
import UIKit
import Charts

/// 周期数据分析与自适应模型研判视图 (集成 iOS 18/26 现代原生 Charts 图表与触觉反馈)
public struct CycleAnalyticsView: View {
    @Query(sort: \PeriodLog.startDate, order: .forward) private var periodLogs: [PeriodLog]

    private var calculator: CycleCalculator {
        CycleCalculator(logs: periodLogs)
    }

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // 1. 自适应模型精度横幅
                    accuracyBanner

                    // 2. 核心四大指标面板
                    metricsGrid

                    // 3. 现代交互式可视化图表 (iOS Charts 引擎)
                    chartsVisualizationSection

                    // 4. 未来 6 个月智能预警与排卵期预判
                    futurePredictionsCard

                    // 5. 周期相阶段与受孕率基准表
                    fertilityOverviewCard

                    // 6. 历史记录趋势列表
                    historyTimelineCard
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("数据研判")
        }
    }

    // MARK: - Subviews

    private var accuracyBanner: some View {
        ModernCard {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.12))
                        .frame(width: 48, height: 48)

                    Image(systemName: "cpu")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.blue)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("自适应推算状态")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)

                    Text(calculator.accuracyRating)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)

                    Text("记录历史越多，指数移动加权算法 (EMA) 预测越精准。")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "平均周期天数",
                value: "\(calculator.calculatedCycleLength) 天",
                subtitle: "基于历史加权演算",
                sfSymbol: "arrow.triangle.2.circlepath",
                accentColor: .purple
            )

            StatCard(
                title: "平均行经时长",
                value: "\(calculator.calculatedPeriodLength) 天",
                subtitle: "行经维持天数",
                sfSymbol: "drop.fill",
                accentColor: Color(red: 0.90, green: 0.35, blue: 0.40)
            )

            StatCard(
                title: "周期规律度",
                value: "\(calculator.regularityScore) 分",
                subtitle: calculator.regularityScore > 80 ? "属于高度稳定周期" : "存在轻微波动",
                sfSymbol: "chart.bar.fill",
                accentColor: .green
            )

            StatCard(
                title: "已归档记录",
                value: "\(periodLogs.count) 次",
                subtitle: "样本周期总数",
                sfSymbol: "doc.text.fill",
                accentColor: .orange
            )
        }
    }

    /// 原生 Apple Charts 图表引擎区域
    private var chartsVisualizationSection: some View {
        VStack(spacing: 16) {
            // 柱状图：历史行经天数趋势图
            ModernCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.40))
                        Text("历史行经时长柱状图")
                            .font(.system(size: 15, weight: .bold))
                        Spacer()
                    }

                    if periodLogs.isEmpty {
                        Text("暂无数据可用于绘制图表，请录入经期记录。")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .padding(.vertical, 20)
                    } else {
                        Chart(periodLogs) { log in
                            BarMark(
                                x: .value("记录日期", dateFormatterShort.string(from: log.startDate)),
                                y: .value("持续天数", log.durationDays)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(red: 0.90, green: 0.35, blue: 0.40), Color(red: 0.95, green: 0.60, blue: 0.65)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .cornerRadius(6)
                        }
                        .frame(height: 160)
                    }
                }
            }

            // 折线图：基础体温 (BBT) 变化曲线图
            ModernCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.blue)
                        Text("基础体温 (BBT) 趋势曲线")
                            .font(.system(size: 15, weight: .bold))
                        Spacer()
                    }

                    if periodLogs.isEmpty {
                        Text("暂无数据可用于绘制体温曲线。")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .padding(.vertical, 20)
                    } else {
                        Chart(periodLogs) { log in
                            LineMark(
                                x: .value("日期", dateFormatterShort.string(from: log.startDate)),
                                y: .value("体温 ℃", log.bbtTemperature)
                            )
                            .foregroundStyle(.blue)
                            .interpolationMethod(.catmullRom)

                            PointMark(
                                x: .value("日期", dateFormatterShort.string(from: log.startDate)),
                                y: .value("体温 ℃", log.bbtTemperature)
                            )
                            .foregroundStyle(.purple)
                        }
                        .chartYScale(domain: 35.8...37.5)
                        .frame(height: 160)
                    }
                }
            }
        }
    }

    private var futurePredictionsCard: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.purple)
                    Text("未来 6 个月预判窗口")
                        .font(.system(size: 15, weight: .bold))
                    Spacer()
                }

                let predictions = calculator.predictFuturePeriodStarts(count: 6)
                if predictions.isEmpty {
                    Text("请先导入或记录至少一次月经历史，激活智能推算。")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                } else {
                    VStack(spacing: 8) {
                        ForEach(Array(predictions.enumerated()), id: \.offset) { index, date in
                            HStack {
                                Text("预计第 \(index + 1) 个周期")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(dateFormatter.string(from: date))
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                            }
                            if index < predictions.count - 1 {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }

    private var fertilityOverviewCard: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.55, green: 0.27, blue: 0.68))
                    Text("各阶段怀孕几率矩阵")
                        .font(.system(size: 15, weight: .bold))
                    Spacer()
                }

                VStack(spacing: 8) {
                    fertilityRow(phase: .menstrual)
                    Divider()
                    fertilityRow(phase: .follicular)
                    Divider()
                    fertilityRow(phase: .fertile)
                    Divider()
                    fertilityRow(phase: .ovulation)
                    Divider()
                    fertilityRow(phase: .luteal)
                }
            }
        }
    }

    private func fertilityRow(phase: CyclePhase) -> some View {
        HStack {
            PhaseBadge(phase: phase)
            Spacer()
            Text(phase.pregnancyProbabilityText)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(phase.color)
        }
    }

    private var historyTimelineCard: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.blue)
                    Text("历史日志归档 (\(periodLogs.count))")
                        .font(.system(size: 15, weight: .bold))
                    Spacer()
                }

                if periodLogs.isEmpty {
                    Text("暂无历史记录，点击上方导入历史即可开启算法训练。")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                } else {
                    VStack(spacing: 10) {
                        ForEach(periodLogs.reversed()) { log in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(dateFormatter.string(from: log.startDate)) ~ \(dateFormatter.string(from: log.endDate))")
                                        .font(.system(size: 13, weight: .bold))
                                    Text("流量: \(log.flowRateText) • \(log.crampsText)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Text("\(log.durationDays) 天")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.40))
                            }
                            Divider()
                        }
                    }
                }
            }
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter
    }

    private var dateFormatterShort: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter
    }
}
