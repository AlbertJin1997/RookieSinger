# Repository Guidelines
> 本文档面向参与 `RookieSinger`（新手歌手）iOS App 开发的工程师 / Agent。代码、注释、提交说明均以简体中文为主，标识符保留英文。

## Project Structure & Module Organization

工程入口为 `RookieSinger.xcodeproj`，所有源码位于 `RookieSinger/` 目录下：

- `RookieSinger/`：源代码根
  - `App/`：应用入口（`RookieSingerApp.swift`、`RootView.swift`、`AppEnvironment.swift`）
  - `Models/`：领域模型（`Song`、`ToolItem`、`Achievement`、`Difficulty`、`AppTab` 等）
  - `Services/`：底层服务（`AudioCaptureService`、`PitchDetector`、`PitchEngine`、`PermissionManager`、`MockDataService`）
  - `ViewModels/`：每个特性一个 `*ViewModel.swift`，与 `Views/` 一一对应
  - `Views/`：按 Tab 划分子目录 — `Training/`、`Library/`、`Tools/`、`Progress/`、`Results/`、`Profile/`、`Singing/`
  - `DesignSystem/`：设计 token（`Theme.swift`）与可复用组件（`AppTabBar`、`DiffBadge`、`GradIcon`）
  - `Assets.xcassets/`：图标、配色
- `RookieSinger_PRD.md`：产品需求与设计基准（颜色、字体、卡片圆角等在此对齐）
- `build/`：Xcode 衍生产物，不入版本控制

架构采用 **MVVM + AppEnvironment 单例式状态层**（基于 `@Observable`）：跨页状态由 `AppEnvironment` 持有，特性内部状态由各 `ViewModel` 持有。

## Build, Test, and Development Commands

仓库使用纯 Xcode 工程，无 SPM / CocoaPods。常用命令：

- 在 Xcode 中打开：`open RookieSinger.xcodeproj`，使用 `RookieSinger` scheme 模拟器运行（目标 iPhone 15 Pro 及以上，390×844pt）
- 命令行构建：`xcodebuild -project RookieSinger.xcodeproj -scheme RookieSinger -destination 'platform=iOS Simulator,name=iPhone 15 Pro' build`
- 清理构建产物：删除 `build/` 与 `DerivedData/`
- 重置 Xcode 索引：删除 `RookieSinger.xcodeproj/xcuserdata/` 后重启 Xcode

> 当前工程**尚未配置单元测试 Target**。新增测试时需先在 Xcode 添加 `RookieSingerTests` Target，再通过 `xcodebuild test` 运行。

## Coding Style & Naming Conventions

- **缩进**：4 空格（Xcode 默认），不混用 Tab
- **类型**：`PascalCase`（`SingingViewModel`、`PitchEngine`）
- **属性 / 方法 / 局部变量**：`camelCase`（`startSinging`、`showingResults`）
- **常量 / 枚举值**：`lowerCamelCase`（`Theme.Color.primary`）
- **文件命名**：与主类型一致（一个文件一个主类型，扩展可同文件）
- **目录归属**：视图按特性分目录，跨特性通用组件放 `DesignSystem/`
- **注释**：使用 `///` 文档注释，描述职责与约束；中文为主，标识符与命令保持英文
- **格式化**：以 Xcode 自带格式为准（未引入 SwiftLint / SwiftFormat）

## Testing Guidelines

- 当前无测试 Target，新增模块时请在 PR 中补齐单元测试（推荐 XCTest，命名 `*Tests.swift`，方法名 `test_<场景>_<预期>`）
- 重点覆盖：音高检测算法（`PitchEngine`、`PitchDetector`）、评分与差值计算（`ResultsViewModel`）、会话生命周期（`AppEnvironment.startSinging` / `finishSinging` / `endSinging`）
- 视图层以 SwiftUI Preview + 手动验收为主；音频相关逻辑需在真机或带麦克风权限的模拟器中回归

## Commit & Pull Request Guidelines

- 提交信息遵循 **Conventional Commits**，用中文描述：
  - `feat: 新增跟唱结果页差值可视化`
  - `fix: 修正 Metronome 切页时音频未停止的问题`
  - `refactor: 抽离 PitchEngine 与 ViewModel 的耦合`
  - `chore: 升级 Xcode 16 兼容设置`
- 单一职责，提交前自检：`xcodebuild build` 通过且无新增 warning
- PR 要求：
  - 描述「改了什么 / 为什么 / 如何验证」，关联 Issue 或 PRD 章节
  - 涉及 UI 变更附 Xcode 预览截图或模拟器截图
  - 涉及权限 / 音频采集 / 数据持久化的变更需在 PR 描述中显式列出
  - 不引入 SPM 依赖 / 第三方库（保持工程轻量）

## Design System & Configuration Tips

- 颜色 / 字体 / 间距 / 圆角 / 阴影一律走 `DesignSystem/Theme.swift` 的 token，**禁止在视图里硬编码十六进制色值**
- 品牌主色 `#E8541D`、演唱页背景单独切暗色 `#130D08`
- 麦克风权限申请走 `Services/PermissionManager.swift`，禁止在 View 内裸调 `AVAudioSession`
- 真机调试需确保 `Info.plist` 已配置 `NSMicrophoneUsageDescription`（模板工程已带示例文案）
