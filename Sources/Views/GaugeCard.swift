import SwiftUI

/// 环形仪表组件（用于 CPU / GPU）
struct GaugeCard: View {
    let title: String
    let subtitle: String
    let value: Double    // 0–100
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)

            ZStack {
                Circle()
                    .stroke(lineWidth: 8)
                    .opacity(0.2)
                    .foregroundColor(color)

                Circle()
                    .trim(from: 0, to: CGFloat(min(value / 100, 1.0)))
                    .stroke(style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .foregroundColor(color)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: value)

                VStack(spacing: 2) {
                    Text(String(format: "%.0f%%", value))
                        .font(.title)
                        .bold()
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 100, height: 100)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

/// 条形进度组件（用于 Memory / Disk）
struct BarCard: View {
    let title: String
    let usedFormatted: String
    let totalFormatted: String
    let percent: Double    // 0–100
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color.opacity(0.2))
                        .frame(height: 20)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(color)
                        .frame(width: max(0, geo.size.width * CGFloat(percent / 100)), height: 20)
                        .animation(.easeInOut(duration: 0.5), value: percent)
                }
            }
            .frame(height: 20)

            HStack {
                Text(usedFormatted)
                    .font(.caption)
                    .bold()
                Spacer()
                Text("of \(totalFormatted)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}
