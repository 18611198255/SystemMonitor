import SwiftUI

/// 运行应用列表
struct ProcessListView: View {
    let apps: [AppProcess]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 表头
            HStack {
                Text("Running Applications")
                    .font(.headline)
                Spacer()
                Text("\(apps.count) apps")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            Divider()

            // 列头
            HStack {
                Text("App").frame(width: 200, alignment: .leading)
                Spacer()
                Text("Memory").frame(width: 80, alignment: .trailing)
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding(.horizontal)
            .padding(.vertical, 4)

            Divider()

            if apps.isEmpty {
                VStack {
                    Spacer()
                    Text("No applications running")
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(apps) { app in
                            ProcessRow(app: app)
                            Divider().padding(.leading, 40)
                        }
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

/// 单个进程行
struct ProcessRow: View {
    let app: AppProcess

    var body: some View {
        HStack(spacing: 12) {
            // 图标
            Group {
                if let icon = app.icon {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "app.fill")
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.secondary)
                }
            }

            // 应用名
            Text(app.name)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer()

            // 内存
            Text(app.memoryFormatted)
                .frame(width: 80, alignment: .trailing)
                .foregroundColor(app.isHighMemory ? .red : .primary)
                .bold(app.isHighMemory)
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(app.isHighMemory ? Color.red.opacity(0.08) : Color.clear)
    }
}
