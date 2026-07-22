import SwiftUI
import SwiftData

/// 批量历史记录导入视图
public struct BatchImportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var csvInputText: String = ""
    @State private var importedCount: Int = 0
    @State private var showSuccessAlert: Bool = false

    public var body: some View {
        NavigationView {
            Form {
                Section(header: Text("极速导入策略")) {
                    Button(action: {
                        ImportExportManager.injectSampleHistory(context: modelContext)
                        importedCount = 4
                        showSuccessAlert = true
                    }) {
                        HStack {
                            Image(systemName: "wand.and.stars")
                                .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.40))
                            VStack(alignment: .leading) {
                                Text("注入 4 个周期示范历史数据")
                                    .font(.system(size: 15, weight: .bold))
                                Text("立即激活“越用越准”指数移动预测模型")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Section(header: Text("粘贴 CSV 格式数据")) {
                    TextEditor(text: $csvInputText)
                        .frame(height: 140)
                        .font(.system(.caption, design: .monospaced))

                    Button(action: {
                        let count = ImportExportManager.parseCSVAndImport(csvText: csvInputText, context: modelContext)
                        importedCount = count
                        showSuccessAlert = true
                    }) {
                        HStack {
                            Spacer()
                            Text("解析并导入 CSV")
                                .font(.system(size: 15, weight: .bold))
                            Spacer()
                        }
                    }
                    .disabled(csvInputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section(header: Text("CSV 格式规范说明")) {
                    Text("StartDate,EndDate,FlowRate,Cramps,BBT,Symptoms,Notes\n2026-03-01,2026-03-05,2,1,36.5,腰酸,个人日志")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("导入历史数据")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .alert("导入完成", isPresented: $showSuccessAlert) {
                Button("确定") { dismiss() }
            } message: {
                Text("成功导入 \(importedCount) 条历史经期记录！智能引擎已自动重构推算模型。")
            }
        }
    }
}
