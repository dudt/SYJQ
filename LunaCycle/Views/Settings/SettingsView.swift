import SwiftUI
import SwiftData
import LocalAuthentication
import UIKit

/// 应用设置与隐私控制视图
public struct SettingsView: View {
    @Query private var periodLogs: [PeriodLog]
    @Environment(\.modelContext) private var modelContext

    @AppStorage("isBiometricEnabled") private var isBiometricEnabled: Bool = false
    @AppStorage("isDiscreteMode") private var isDiscreteMode: Bool = false
    @AppStorage("reminderDaysBefore") private var reminderDaysBefore: Int = 2

    @State private var csvExportText: String = ""
    @State private var showExportShare: Bool = false

    public var body: some View {
        NavigationView {
            Form {
                Section(header: Text("隐私与安全")) {
                    Toggle(isOn: $isBiometricEnabled) {
                        HStack {
                            Image(systemName: "faceid")
                                .foregroundColor(.blue)
                            Text("Face ID / 生物识别应用锁")
                        }
                    }
                    .onChange(of: isBiometricEnabled) { oldValue, newValue in
                        if newValue {
                            authenticateWithBiometrics()
                        }
                    }

                    Toggle(isOn: $isDiscreteMode) {
                        HStack {
                            Image(systemName: "eye.slash")
                                .foregroundColor(.purple)
                            Text("隐蔽伪装模式 (隐藏敏感应用名称)")
                        }
                    }
                }

                Section(header: Text("智能提醒")) {
                    Picker("预计经期到来前提醒", selection: $reminderDaysBefore) {
                        Text("提前 1 天").tag(1)
                        Text("提前 2 天").tag(2)
                        Text("提前 3 天").tag(3)
                        Text("不提醒").tag(0)
                    }
                }

                Section(header: Text("数据管理与备份")) {
                    Button(action: {
                        csvExportText = ImportExportManager.exportToCSV(logs: periodLogs)
                        showExportShare = true
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.green)
                            Text("导出完整 CSV 数据档案")
                                .foregroundColor(.primary)
                        }
                    }

                    Button(role: .destructive, action: deleteAllData) {
                        HStack {
                            Image(systemName: "trash")
                            Text("清空所有历史数据")
                        }
                    }
                }

                Section(header: Text("系统与版本信息")) {
                    HStack {
                        Text("应用名称")
                        Spacer()
                        Text(isDiscreteMode ? "Personal Notes" : "LunaCycle")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("最低兼容系统")
                        Spacer()
                        Text("iOS 16.0+")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("自适应预测算法")
                        Spacer()
                        Text("EMA 2.0 (Live)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Sideloading 签名适配")
                        Spacer()
                        Text("AltStore / TrollStore / Sideloadly")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(isDiscreteMode ? "设置" : "LunaCycle 设置")
            .sheet(isPresented: $showExportShare) {
                ShareSheet(items: [csvExportText])
            }
        }
    }

    private func authenticateWithBiometrics() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "验证身份以开启 Face ID 保护") { success, _ in
                DispatchQueue.main.async {
                    if !success {
                        isBiometricEnabled = false
                    }
                }
            }
        } else {
            isBiometricEnabled = false
        }
    }

    private func deleteAllData() {
        for log in periodLogs {
            modelContext.delete(log)
        }
    }
}

/// iOS 原生分享系统组件
struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
