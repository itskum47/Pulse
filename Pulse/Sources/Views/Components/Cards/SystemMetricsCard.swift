import SwiftUI

struct SystemMetricsCard: View {
    let cpuUsage: Double
    let memoryUsage: Double
    let memoryText: String
    let diskUsage: Double
    let diskText: String
    let temperature: Double
    let temperatureText: String
    
    // Arrays for history
    let cpuHistory: [Double]
    let memoryHistory: [Double]
    let diskHistory: [Double]
    let tempHistory: [Double]
    
    var body: some View {
        GlassCard {
            VStack(spacing: 16) {
                MetricRow(title: "CPU Usage", value: String(format: "%.0f%%", cpuUsage), icon: "cpu", history: cpuHistory)
                MetricRow(title: "Memory", value: memoryText, icon: "memorychip", history: memoryHistory)
                MetricRow(title: "Disk Usage", value: diskText, icon: "internaldrive", history: diskHistory)
                MetricRow(title: "Temperature", value: temperatureText, icon: "thermometer", history: tempHistory)
            }
        }
    }
}

struct MetricRow: View {
    let title: String
    let value: String
    let icon: String
    let history: [Double]
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .frame(width: 20)
                .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .lineLimit(1)
            
            Spacer()
            
            // Sparkline
            SparklineView(data: history, color: Color(red: 1.0, green: 0.23, blue: 0.23))
                .frame(width: 60, height: 20)
                .padding(.trailing, 12)
            
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 80, alignment: .trailing)
        }
    }
}
