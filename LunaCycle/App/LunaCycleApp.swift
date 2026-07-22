import SwiftUI
import SwiftData
import LocalAuthentication

@main
struct LunaCycleApp: App {
    @AppStorage("isBiometricEnabled") private var isBiometricEnabled: Bool = false
    @AppStorage("isDiscreteMode") private var isDiscreteMode: Bool = false
    @State private var isUnlocked: Bool = false

    var body: some Scene {
        WindowGroup {
            Group {
                if isBiometricEnabled && !isUnlocked {
                    biometricUnlockScreen
                } else {
                    mainTabView
                }
            }
            .onAppear {
                if !isBiometricEnabled {
                    isUnlocked = true
                }
            }
        }
        .modelContainer(for: PeriodLog.self)
    }

    /// 主 App 底部 Tab 导航
    private var mainTabView: some View {
        TabView {
            CustomCalendarView()
                .tabItem {
                    Label("日历", systemImage: "calendar")
                }

            CycleAnalyticsView()
                .tabItem {
                    Label("数据研判", systemImage: "chart.line.uptrend.xyaxis")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
        .tint(Color(red: 0.90, green: 0.35, blue: 0.40))
    }

    /// 解锁界面
    private var biometricUnlockScreen: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color(red: 0.90, green: 0.35, blue: 0.40).opacity(0.15))
                    .frame(width: 88, height: 88)

                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.40))
            }

            Text(isDiscreteMode ? "Personal Notes" : "LunaCycle 已加密")
                .font(.system(size: 22, weight: .bold))

            Text("请使用 Face ID 或密码解锁以进入应用")
                .font(.system(size: 14))
                .foregroundColor(.secondary)

            Button(action: authenticate) {
                HStack {
                    Image(systemName: "faceid")
                    Text("立即解锁")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(Color(red: 0.90, green: 0.35, blue: 0.40))
                )
            }

            Spacer()
        }
        .onAppear(perform: authenticate)
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "访问 LunaCycle 私密生理数据") { success, _ in
                DispatchQueue.main.async {
                    if success {
                        isUnlocked = true
                    }
                }
            }
        } else {
            // 设备无生物识别支持时直接解锁
            isUnlocked = true
        }
    }
}
