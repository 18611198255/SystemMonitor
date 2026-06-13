import Foundation
import AppKit
import IOKit

/// 系统监控数据采集服务
final class SystemMonitorService {

    // MARK: - Public

    func collectAll() -> SystemInfo {
        let cpu = collectCPU()
        let gpu = collectGPU()
        let memory = collectMemory()
        let disk = collectDisk()
        let apps = collectRunningApps()

        return SystemInfo(
            cpuUsage: cpu.usage,
            cpuCores: cpu.cores,
            gpuUsage: gpu.usage,
            gpuName: gpu.name,
            memoryUsed: memory.used,
            memoryTotal: memory.total,
            diskUsed: disk.used,
            diskTotal: disk.total,
            runningApps: apps
        )
    }

    // MARK: - CPU

    private func collectCPU() -> (usage: Double, cores: Int) {
        let cores = ProcessInfo.processInfo.activeProcessorCount

        var size = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        var cpuLoad = host_cpu_load_info()

        let result = withUnsafeMutablePointer(to: &cpuLoad) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &size)
            }
        }

        guard result == KERN_SUCCESS else {
            return (0, cores)
        }

        let user = Double(cpuLoad.cpu_ticks.0)
        let system = Double(cpuLoad.cpu_ticks.1)
        let idle = Double(cpuLoad.cpu_ticks.2)
        let nice = Double(cpuLoad.cpu_ticks.3)
        let total = user + system + idle + nice

        guard total > 0 else { return (0, cores) }

        let usage = ((user + system + nice) / total) * 100.0
        return (min(usage, 100), cores)
    }

    // MARK: - GPU

    private func collectGPU() -> (usage: Double, name: String) {
        let name = getGPUName()
        let usage = getGPUUsage()
        return (usage, name)
    }

    private func getGPUName() -> String {
        var iterator: io_iterator_t = 0
        let matchingDict = IOServiceMatching("IOAccelerator")
        guard IOServiceGetMatchingServices(kIOMainPortDefault, matchingDict, &iterator) == KERN_SUCCESS else {
            return "Unknown GPU"
        }

        var gpuName = "Unknown GPU"
        var entry = IOIteratorNext(iterator)
        while entry != 0 {
            if let modelData = IORegistryEntryCreateCFProperty(entry, "model" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Data {
                if let model = String(data: modelData, encoding: .utf8)?.trimmingCharacters(in: .controlCharacters) {
                    gpuName = model
                }
            }
            IOObjectRelease(entry)
            entry = IOIteratorNext(iterator)
        }
        IOObjectRelease(iterator)
        return gpuName
    }

    private func getGPUUsage() -> Double {
        // 通过 ioreg 获取 GPU 使用率（Apple Silicon 通用方法）
        let task = Process()
        task.launchPath = "/usr/sbin/ioreg"
        task.arguments = ["-c", "IOAccelerator", "-r", "-d", "1"]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.launch()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()

        guard let output = String(data: data, encoding: .utf8) else { return 0 }

        // 解析 "GPU Core Utilization" 或 "Device Utilization %"
        let patterns = [
            "\"GPU Core Utilization\"=(\\d+)",
            "\"Device Utilization %\"=(\\d+)",
            "\"gpu-core-utilization\"=(\\d+)"
        ]

        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []),
               let match = regex.firstMatch(in: output, options: [], range: NSRange(output.startIndex..., in: output)),
               let range = Range(match.range(at: 1), in: output) {
                return Double(output[range]) ?? 0
            }
        }

        return 0
    }

    // MARK: - Memory

    private func collectMemory() -> (used: UInt64, total: UInt64) {
        let total = ProcessInfo.processInfo.physicalMemory

        var pageSize: vm_size_t = 0
        host_page_size(mach_host_self(), &pageSize)

        var stats = vm_statistics64()
        var size = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &size)
            }
        }

        guard result == KERN_SUCCESS else {
            return (0, total)
        }

        let activePages = UInt64(stats.active_count)
        let wirePages = UInt64(stats.wire_count)
        let compressedPages = UInt64(stats.compressor_page_count)

        let usedPages = activePages + wirePages + compressedPages
        let used = usedPages * UInt64(pageSize)

        return (used, total)
    }

    // MARK: - Disk

    private func collectDisk() -> (used: UInt64, total: UInt64) {
        guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()) else {
            return (0, 0)
        }
        let total = (attrs[.systemSize] as? NSNumber)?.uint64Value ?? 0
        let free  = (attrs[.systemFreeSize] as? NSNumber)?.uint64Value ?? 0
        return (total - free, total)
    }

    // MARK: - Running Apps

    private func collectRunningApps() -> [AppProcess] {
        let apps = NSWorkspace.shared.runningApplications
            .filter { app in
                // 只保留用户 GUI 应用
                app.activationPolicy == .regular || app.activationPolicy == .accessory
            }
            .compactMap { app -> AppProcess? in
                let pid = Int(app.processIdentifier)
                let mem = processMemory(pid: pid)

                return AppProcess(
                    id: pid,
                    name: app.localizedName ?? "Unknown",
                    bundleIdentifier: app.bundleIdentifier,
                    icon: app.icon,
                    memoryUsage: mem
                )
            }
            .filter { $0.memoryUsage > 0 }
            .sorted { $0.memoryUsage > $1.memoryUsage }

        return apps
    }

    /// 获取指定进程的内存占用（字节）
    private func processMemory(pid: Int) -> UInt64 {
        var info = proc_taskinfo()
        let size = Int32(MemoryLayout<proc_taskinfo>.size)
        let result = proc_pidinfo(Int32(pid), PROC_PIDTASKINFO, 0, &info, size)
        guard result > 0 else { return 0 }
        return info.pti_resident_size
    }

}
