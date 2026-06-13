import Foundation

/// 系统硬件信息的汇总模型
struct SystemInfo {
    var cpuUsage: Double          // 0–100 (%)
    var cpuCores: Int
    var gpuUsage: Double          // 0–100 (%)
    var gpuName: String
    var memoryUsed: UInt64        // bytes
    var memoryTotal: UInt64       // bytes
    var diskUsed: UInt64          // bytes
    var diskTotal: UInt64         // bytes
    var runningApps: [AppProcess]

    var memoryUsagePercent: Double {
        guard memoryTotal > 0 else { return 0 }
        return Double(memoryUsed) / Double(memoryTotal) * 100
    }

    var diskUsagePercent: Double {
        guard diskTotal > 0 else { return 0 }
        return Double(diskUsed) / Double(diskTotal) * 100
    }
}
