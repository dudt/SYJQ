import SwiftUI
import SwiftData
import UIKit

/// 月经记录表单 (支持选择开始日期到结束日期，即几号到几号)
public struct PeriodLogSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var startDate: Date
    @State private var endDate: Date
    @State private var flowRate: Int = 2
    @State private var crampsSeverity: Int = 0
    @State private var bbtTemperature: Double = 36.5
    @State private var selectedSymptoms: Set<String> = []
    @State private var notes: String = ""

    private let allSymptoms = ["腰酸", "胸胀", "头痛", "易怒", "疲劳", "腹胀", "皮肤变差", "食欲大增", "失眠", "小腹冷痛"]

    public init(initialDate: Date = Date()) {
        _startDate = State(initialValue: initialDate)
        _endDate = State(initialValue: Calendar.current.date(byAdding: .day, value: 4, to: initialDate) ?? initialDate)
    }

    public var body: some View {
        NavigationView {
            Form {
                Section(header: Text("经期时间段 (选择几号到几号)")) {
                    DatePicker("开始日期 (第一天行经)", selection: $startDate, displayedComponents: .date)
                    DatePicker("结束日期 (最后一天行经)", selection: $endDate, in: startDate..., displayedComponents: .date)
                    
                    HStack {
                        Text("本次行经持续")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(durationDays) 天")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.40))
                    }
                }

                Section(header: Text("流量与痛经指标")) {
                    Picker("流量大小", selection: $flowRate) {
                        Text("点滴 (极少)").tag(0)
                        Text("少量").tag(1)
                        Text("适中").tag(2)
                        Text("较多").tag(3)
                    }

                    Picker("痛经程度", selection: $crampsSeverity) {
                        Text("无痛感").tag(0)
                        Text("轻微酸胀").tag(1)
                        Text("中度阵痛").tag(2)
                        Text("剧烈不适").tag(3)
                    }

                    HStack {
                        Text("基础体温 (BBT)")
                        Spacer()
                        TextField("36.5", value: $bbtTemperature, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("℃")
                            .foregroundColor(.secondary)
                    }
                }

                Section(header: Text("伴随症状标记")) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                        ForEach(allSymptoms, id: \.self) { symptom in
                            let isSelected = selectedSymptoms.contains(symptom)
                            Button(action: {
                                triggerHaptic()
                                if isSelected {
                                    selectedSymptoms.remove(symptom)
                                } else {
                                    selectedSymptoms.insert(symptom)
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 12))
                                    Text(symptom)
                                        .font(.system(size: 13, weight: .medium))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(isSelected ? Color(red: 0.90, green: 0.35, blue: 0.40).opacity(0.15) : Color(uiColor: .tertiarySystemFill))
                                .foregroundColor(isSelected ? Color(red: 0.90, green: 0.35, blue: 0.40) : .primary)
                                .cornerRadius(10)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section(header: Text("备注")) {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
            }
            .navigationTitle("记录月经")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        triggerHaptic()
                        saveLog()
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .bold))
                }
            }
        }
    }

    private var durationDays: Int {
        let comp = Calendar.current.dateComponents([.day], from: startDate, to: endDate)
        return max(1, (comp.day ?? 0) + 1)
    }

    private func saveLog() {
        let symptomsJoined = Array(selectedSymptoms).joined(separator: ",")
        let newLog = PeriodLog(
            startDate: startDate,
            endDate: endDate,
            flowRateRaw: flowRate,
            crampsSeverityRaw: crampsSeverity,
            bbtTemperature: bbtTemperature,
            symptomsJoined: symptomsJoined,
            notes: notes
        )
        modelContext.insert(newLog)
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
