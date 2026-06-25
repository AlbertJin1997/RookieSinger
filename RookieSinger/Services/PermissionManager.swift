import Foundation
import AVFoundation

/// 麦克风权限封装。
/// iOS 17 起使用 `AVAudioApplication.requestRecordPermission`。
enum PermissionManager {
    /// 当前权限状态
    static var recordStatus: AVAudioApplication.recordPermission {
        AVAudioApplication.shared.recordPermission
    }

    /// 请求麦克风权限
    /// - Returns: true = 已授权
    static func requestRecord() async -> Bool {
        await withCheckedContinuation { cont in
            AVAudioApplication.requestRecordPermission { granted in
                cont.resume(returning: granted)
            }
        }
    }
}
