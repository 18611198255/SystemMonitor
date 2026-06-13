import AppKit

/// 用户 GUI 应用进程信息
struct AppProcess: Identifiable, Hashable {
    let id: Int            // pid
    let name: String
    let bundleIdentifier: String?
    let icon: NSImage?
    let memoryUsage: UInt64    // bytes

    /// 是否高内存占用（超过 1GB 则标红）
    var isHighMemory: Bool {
        memoryUsage > 1_073_741_824 // > 1 GB
    }

    /// 格式化内存显示
    var memoryFormatted: String {
        ByteCountFormatter.string(fromByteCount: Int64(memoryUsage), countStyle: .memory)
    }
}
