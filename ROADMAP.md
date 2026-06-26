# RookieSinger · 实施路线图（ROADMAP）

> 本文档追踪 `RookieSinger` 当前实现进度与 v1 范围内的缺口，对位 `RookieSinger_PRD.md`。
> 维护节奏：每完成 P0/P1 一项时同步勾选；里程碑推进时同步更新 PRD §12 状态列。

## 文档元信息

| 字段 | 值 |
|---|---|
| 文档名 | ROADMAP.md |
| 当前基线 | commit `5ae3ff6`（feat: 完整实现 RookieSinger iOS App） |
| 对应 PRD | `RookieSinger_PRD.md` v1.0.1 |
| 最后更新 | 2026-06-25 |
| 状态 | 进行中（M0–M2 已完成，M3 进行中，M4–M7 未开始） |

---

## 1. 当前基线（已实现）

### 1.1 工程脚手架
- [x] Xcode 工程 `RookieSinger.xcodeproj`、5 Tab 骨架、`AppTabBar` 主导航
- [x] 设计 token `Theme`（颜色 / 圆角 / 间距 / 阴影）
- [x] 通用组件 `DiffBadge` / `GradIcon`
- [x] `AppEnvironment` 全局状态（`@Observable`）
- [x] 仓库根 `AGENTS.md` 贡献者指南

### 1.2 视图层
- [x] Tab 1 训练（`Views/Training/TrainingView`）
- [x] Tab 2 曲库（`Views/Library/LibraryView`）
- [x] Tab 3 工具（`Views/Tools/ToolsView` + 5 子工具：音阶 / 持续音 / 音程 / 元音 / 节拍器）
- [x] Tab 4 进度（`Views/Progress/ProgressView`：趋势图 / 成就墙 / 打卡卡）
- [x] Tab 5 我的（`Views/Profile/ProfileView`：用户卡 / 等级 / 菜单入口）
- [x] 跟唱进行中页（`Views/Singing/SingingView` + 模式切换 + 暗色沉浸）
- [x] 练习结束结果页（`Views/Results/ResultsView`）

### 1.3 服务层
- [x] `PitchDetector`：NSDF 自相关基频检测（80–1200 Hz，4096 样本 / 帧）
- [x] `AudioCaptureService`：AVAudioEngine 实时采集 + 麦克风权限
- [x] `PitchEngine`：音高曲线几何 + mock 用户曲线
- [x] `PermissionManager`：麦克风权限申请
- [x] `ToolAudioController`：工具页音频控制
- [x] `MockDataService`：6 首示例歌、3 训练任务、4 工具、6 成就、7 天趋势（全部静态 mock）

### 1.4 数据模型（`RookieSinger/Models/`）
- [x] `Song` / `ToolItem` / `Achievement` / `TaskItem` / `Difficulty` / `AppTab` / `SingingMode`

### 1.5 文档
- [x] `RookieSinger_PRD.md` v1.0.1
- [x] `AGENTS.md` v1.0（仓库根）

---

## 2. v1 范围缺口（待实现）

### 2.1 P0 · 核心跟唱闭环
阻塞 M1「完整跑通」，必须先完成。

- [ ] **`Player` 伴奏播放引擎**（`Services/Audio/Player.swift`）
  - 移调 -12..+12 半音、变速 0.5..1.25
  - 关联 PRD：§4.6 / §6.1 / §7.1
- [ ] **`Recorder` 用户演唱录音**（`Services/Audio/Recorder.swift`）
  - 输出 `Documents/Sessions/*.m4a`
  - 关联 PRD：§7.1 / §7.4
- [ ] **`Scorer` 评分模型**（`Services/Scoring/Scorer.swift`）
  - 句分 = 0.7×音准分 + 0.2×节奏分 + 0.1×稳定度分
  - 关联 PRD：§6.2
- [ ] **`PitchAligner` 起唱对齐**（`Services/Scoring/PitchAligner.swift`）
  - 关联 PRD：§6.2
- [ ] **`Grader` 等级映射**（`Services/Scoring/Grader.swift`）
  - S/A/B/C 映射、耳机 / 外放模式差异
  - 关联 PRD：§6.2 / §6.3
- [ ] **跟唱中来电 / 后台 / 退出处理**
  - 来电自动暂停并保存到「未完成」会话
  - 后台 30s 内可恢复
  - 退出二次确认
  - 关联 PRD：§9 / §10.3
- [ ] **麦克风权限回收 / 误触引导**
  - 权限回收提示 + 一键跳设置
  - 关联 PRD：§9
- [ ] **`SettingsStore` / `SessionRepository` / `CoreDataStack` 持久化**（`Storage/` 目录）
  - 设置项、训练记录、会话结果落库
  - 关联 PRD：§5 / §7.1

### 2.2 P1 · 训练闭环（M4）+ 设置子页
不阻塞 M1 跑通，但缺失会让用户无法完整体验。

- [ ] **`Onboarding` 首启引导**（`Features/Onboarding/` 目录）
  - 欢迎页 3 屏 → 麦克风授权 → 音准基线测试 5–8 音 → 音域测试 → 首启结果卡 → 推荐计划预览
  - 关联 PRD：§8.1
- [ ] **`User` 模型 + 基线分 / 音域字段**
  - `vocalRangeLow` / `vocalRangeHigh` / `baselineScore` / `level`
  - 关联 PRD：§5
- [ ] **每日任务动态生成**（替换 `MockDataService.tasks` 静态数组）
  - 关联 PRD：§1.3 / §4.1
- [ ] **设置子页**（`Features/Profile/SettingsView` 及子页）
  - 音频：输出方式（耳机 / 外放 / 单耳塞）、耳返、外放伴奏音量上限、麦克风增益
  - 演唱偏好：默认移调、默认速度、评分严格度
  - 数据：清空录音、清空练习记录、导出 JSON
  - 通用：深色模式（默认开）、通知、关于
  - 关联 PRD：§4.5
- [ ] **Profile 5 个入口子页**
  - 我的音准趋势 / 我的成就 / 下载录音 / 收藏曲库
  - 关联 PRD：§4.5
- [ ] **深色模式（系统级）**
  - 关联 PRD：§4.5

### 2.3 P2 · 内容与数据
- [ ] **6 首歌曲音频文件 + 音高参考线 + 伴奏制作**（M5）
  - 关联 PRD：§4.2
- [ ] **真实训练记录 + 打卡连续天数累加**（替换 mock trend）
  - 关联 PRD：§4.4
- [ ] **成就解锁事件总线**（替换 mock unlocked）
  - 关联 PRD：§4.4
- [ ] **通知 / 关于 / 反馈 / 隐私页面**
  - 关联 PRD：§4.5

### 2.4 P3 · 工程化与验收
- [ ] **单元测试 Target** `RookieSingerTests`
  - 重点覆盖：PitchDetector 算法 / Scorer 评分边界 / AppEnvironment 状态机
  - 关联：AGENTS.md
- [ ] **Dynamic Type / 暗色视觉** QA 回归
  - 关联 PRD：§10.2 / §10.4
- [ ] **性能验收**（启动 ≤ 1.5s / 演唱页 60fps / 内存 ≤ 200MB / 音高延迟 ≤ 100ms）
  - 关联 PRD：§10.3

---

## 3. v1 范围外（暂不做）

### 3.1 v1.1 / v1.2 候选（PRD §14.2）
- 歌曲导入（mp3 / m4a / wav）
- iCloud 同步会话与设置
- 录音 A/B 回放
- 训练日历与月历热力图
- 详细歌曲详情页
- Widget（每日打卡）
- Apple Music 集成

### 3.2 v2.0 远期（PRD §14.3）
- Android 端
- Apple Watch 应用
- Live Activity（演唱中灵动岛）
- AI 文字点评

### 3.3 v1 Out of Scope（PRD §1.5）
- 真人视频课 / 直播课 / AI 聊天点评
- 社交、K 歌、合唱、好友系统
- Android / Web / iPad 端
- 付费订阅 / 商城 / 第三方曲库版权
- 多账号体系

---

## 4. 建议下一步

P0 起步点建议：**`Player` + `Scorer` + `Recorder`** —— 三块一起补齐即可打通「播放伴奏 → 采集演唱 → 计算评分 → 落库」核心循环；当前 `SingingView` / `ResultsView` 仍以 mock 数据演示，未接真实算法。

执行顺序建议：
1. `Player`（先把伴奏放出来，跟唱页才有真实输入源）
2. `Recorder` + 把 `AudioCaptureService` 的 buffer 同时写文件
3. `PitchAligner`（把录到的 pitch 序列与参考线对齐）
4. `Scorer` + `Grader`（输出每句分 + 总分 + 等级）
5. `SessionRepository` 落库 + `ResultsViewModel` 改用真实数据

---

## 5. 维护说明

- 每完成 P0/P1 一项：把对应 `- [ ]` 改为 `- [x]`，并在该项下补 commit hash 与日期
- 里程碑推进时：同步更新 `RookieSinger_PRD.md` §12 状态列
- 跨版本变更：在本文档底部追加「变更记录」段（首版可省略）
- 新增需求：先写进本文档再动代码，避免无追踪的功能蔓延
