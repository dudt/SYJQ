# 🌸 LunaCycle - iOS 智能自适应经期与生理周期记录应用 (iOS 17+)

LunaCycle 是一款专为 iOS 平台打造的优雅、隐私极佳且功能全面的生理期与受孕率跟踪应用。应用采用 **SwiftUI** 与 Apple 现代持久化框架 **SwiftData** 开发（兼容 iOS 17.0+ 系统），内置**指数移动加权自适应推算引擎（EMA）**，实现**“用户越使用，推算越精准”**。

结合 GitHub Actions 自动化编译工作流，只需将本仓库推送至 GitHub，系统即可**自动完成 Xcode 编译打包并出包为 `.ipa` 文件**，可直接下载并使用 **AltStore, Sideloadly, TrollStore, LiveContainer 或 Signum** 自签名安装到 iPhone 上。

---

## ✨ 核心特性与功能亮点

### 1. 越用越准的自适应推算引擎 (EMA 2.0)
- **动态周期学习**：自动计算历史周期的指数移动加权平均值（EMA），对近期发生的周期变动赋予更高权重。
- **规律度量化打分**：实时计算方差与标准差，输出 0~100 分的生理规律度得分。
- **未来 6 个月趋势预测**：基于最新校准的模型，提前预判未来半年每一个周期的经期窗口与排卵期。

### 2. 独创阶段图例与怀孕几率透视 (严格无 AI / Emoji 风格)
全新设计系统全量采用 Apple 原生 **SF Symbols 矢量图标** 与专属色彩，拒绝任何低质或模板化的 Emoji 风格：

| 生理阶段 | 主题色彩 | SF Symbol | 怀孕几率等级 | 说明与建议 |
| :--- | :--- | :--- | :--- | :--- |
| **月经期** | 玫瑰珊瑚红 (`#E65B65`) | `drop.fill` | 极低 (< 1%) | 子宫内膜脱落，宜保暖休息 |
| **预测经期** | 虚线珊瑚红 | `calendar.badge.clock` | 极低 (< 1%) | 智能引擎推算的未来行经期 |
| **排酸/恢复期 (卵泡期)** | 薄荷翡翠绿 (`#34A853`) | `leaf.fill` | 较低 (2%~5%) | 雌激素上升，适合拉伸与恢复 |
| **排卵期 / 易孕期** | 阿麦斯紫 (`#A569BD`) | `oval.portrait.fill` | 高 (15%~28%) | 卵泡成熟，受孕概率上升 |
| **排卵日** | 璀璨耀紫 (`#8E44AD`) | `sparkles` | 极高/峰值 (33%) | 成熟卵子排出，受孕黄金窗口 |
| **黄体期** | 暖金琥珀 (`#F39C12`) | `sun.max.fill` | 极低 (< 1%) | 体温略升，注意调节睡眠情绪 |
| **平稳期** | 雅致石灰 (`#808C99`) | `shield.fill` | 较低 (< 3%) | 生理指标平稳，低风险时段 |

### 3. 便捷记录与历史数据批量导入
- **灵活日期段选择**：支持一键勾选“几号到几号”的整段行经期。
- **伴随症状与流量追踪**：记录流量大小、痛经等级、基础体温（BBT）及伴随症状（腰酸、胸胀、头痛等）。
- **一键导入示范与 CSV 数据**：可批量导入过去几个月的历史记录，瞬间激活算法学习。

### 4. 极致隐私与安全
- **Face ID / Touch ID 应用锁**：防止他人查看私密生理数据。
- **隐蔽伪装模式**：开启后主界面与标题伪装为普通的日志应用 (`Personal Notes`)。
- **全本地离线存储**：数据仅保存在本机 SwiftData 数据库，支持导出为标准 CSV 档案。

---

## 🚀 GitHub Actions 自动编译出包 `.ipa` 说明

本项目已配置完整的 GitHub Actions CI/CD 工作流 (`.github/workflows/build-ipa.yml`)。

### 1. 触发构建 `.ipa`
1. 将当前项目代码推送 (Push) 到您的 GitHub 仓库的 `main` 分支：
   ```bash
   git add .
   git commit -m "Feat: Complete LunaCycle Period Tracker app"
   git push origin main
   ```
2. 登录 GitHub 进入您的仓库，点击 **Actions** 标签页。
3. 您会看到正在自动运行的 **Build LunaCycle IPA** 工作流。

### 2. 下载与安装 `.ipa`
1. 工作流运行完成后（约 2~3 分钟），点击该次工作流任务记录。
2. 滚动到页面底部的 **Artifacts** 区域。
3. 点击 **LunaCycle-Unsigned-IPA** 下载压缩包，解压后即可获得 `LunaCycle.ipa` 文件。
4. 使用以下任意签名工具安装到您的 iPhone 上：
   - **AltStore / AltServer**
   - **Sideloadly**
   - **TrollStore (巨魔)**
   - **LiveContainer**
   - **Signum / AppCake / Bullfrog Assistant**

---

## 🛠️ 本地代码结构说明

```
SY/
├── .github/workflows/build-ipa.yml  # GitHub Actions 自动构建打包 IPA 工作流
├── LunaCycle/
│   ├── App/
│   │   └── LunaCycleApp.swift       # 入口文件、SwiftData 容器与 Face ID 解锁
│   ├── Models/
│   │   ├── CyclePhase.swift         # 各阶段定义、颜色、SF Symbol 与受孕几率评级
│   │   ├── PeriodLog.swift          # 经期记录模型 (流量, 痛经, 基础体温, 伴随症状)
│   │   ├── CycleCalculator.swift    # 越用越准自适应指数移动加权算法 (EMA)
│   │   └── ImportExportManager.swift# CSV/JSON 历史数据导入与导出
│   ├── Views/
│   │   ├── Calendar/
│   │   │   ├── CustomCalendarView.swift # 交互式全景日历视图
│   │   │   └── PhaseLegendView.swift    # 阶段色彩与受孕率说明指南
│   │   ├── Log/
│   │   │   ├── PeriodLogSheet.swift     # 经期范围选择 (几号到几号) 表单 Sheet
│   │   │   └── BatchImportView.swift    # 历史记录批量/示例数据导入
│   │   ├── Analytics/
│   │   │   └── CycleAnalyticsView.swift # 规律度得分、未来6个月预判与受孕矩阵
│   │   └── Settings/
│   │       └── SettingsView.swift       # Face ID、隐蔽模式、数据导出与清空
│   └── Components/
│       ├── PhaseBadge.swift         # 规范化阶段胶囊图章
│       ├── ModernCard.swift         # 现代化微光卡片
│       └── StatCard.swift           # 数据统计指标卡
├── project.yml                      # XcodeGen 工程生成配置文件
└── ExportOptions.plist              # 免签名 IPA 导出配置文件
```

---

## 📄 许可协议
LunaCycle 项目基于 MIT License 协议开源。
