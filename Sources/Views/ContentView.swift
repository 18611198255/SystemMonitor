import SwiftUI

struct ContentView: View {
    @State private var systemInfo: SystemInfo?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = SystemMonitorService()

    var body: some View {
        VStack(spacing: 0) {
            // 顶部标题栏
            headerView

            Divider()

            // 主内容
            if let error = errorMessage, systemInfo == nil {
                errorView(error)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // 4 个指针仪表盘，同一行
                        gaugesRow
                        // 进程列表
                        processListSection
                    }
                    .padding(16)
                }
            }

            Divider()

            // 底部状态栏
            footerView
        }
        .frame(minWidth: 660, idealWidth: 720, minHeight: 540, idealHeight: 620)
        .onAppear {
            refresh()
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Image(systemName: "gauge.with.dots.needle.33percent")
                .font(.title2)
                .foregroundColor(.accentColor)
            Text("System Monitor")
                .font(.title2)
                .bold()
            Spacer()
            Button(action: refresh) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.clockwise")
                    Text("Refresh")
                }
            }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(isLoading)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }

    // MARK: - 4 Gauge Cards Row (CPU / GPU / Memory / Disk)

    private var gaugesRow: some View {
        HStack(spacing: 12) {
            if let info = systemInfo {
                GaugeCard(
                    title: "CPU",
                    subtitle: "\(info.cpuCores) cores",
                    value: info.cpuUsage,
                    color: gaugeColor(info.cpuUsage)
                )
                GaugeCard(
                    title: "GPU",
                    subtitle: info.gpuName,
                    value: info.gpuUsage,
                    color: gaugeColor(info.gpuUsage)
                )
                GaugeCard(
                    title: "Memory",
                    subtitle: ByteCountFormatter.string(fromByteCount: Int64(info.memoryUsed), countStyle: .memory),
                    value: info.memoryUsagePercent,
                    color: gaugeColor(info.memoryUsagePercent)
                )
                GaugeCard(
                    title: "Disk",
                    subtitle: ByteCountFormatter.string(fromByteCount: Int64(info.diskUsed), countStyle: .file),
                    value: info.diskUsagePercent,
                    color: gaugeColor(info.diskUsagePercent)
                )
            } else {
                ForEach(["CPU", "GPU", "Memory", "Disk"], id: \.self) { title in
                    GaugeCard(title: title, subtitle: "N/A", value: 0, color: .gray)
                        .redacted(reason: .placeholder)
                }
            }
        }
    }

    // MARK: - Process List

    private var processListSection: some View {
        ProcessListView(apps: systemInfo?.runningApps ?? [])
            .frame(minHeight: 240)
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack {
            if isLoading {
                ProgressView()
                    .scaleEffect(0.7)
                    .padding(.trailing, 4)
                Text("Refreshing...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else if let info = systemInfo {
                Text("Last updated: \(formattedNow())")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(info.runningApps.count) running applications")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    // MARK: - Error

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text("Failed to load system information")
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
            Button("Retry", action: refresh)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helpers

    private func refresh() {
        isLoading = true
        errorMessage = nil
        DispatchQueue.global(qos: .userInitiated).async {
            let info = service.collectAll()
            DispatchQueue.main.async {
                systemInfo = info
                isLoading = false
            }
        }
    }

    private func gaugeColor(_ value: Double) -> Color {
        switch value {
        case 0..<50:  return .green
        case 50..<80: return .orange
        default:      return .red
        }
    }

    private func formattedNow() -> String {
        let f = DateFormatter()
        f.timeStyle = .medium
        return f.string(from: Date())
    }
}
