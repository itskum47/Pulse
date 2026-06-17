import SwiftUI

struct CircularGauge: View {
    let title: String
    let value: Double // 0.0 to 100.0 (or percentage)
    let color: Color
    
    // Scale value to 0.0 - 1.0 for the stroke trim
    private var normalizedValue: Double {
        max(0, min(1, value / 100.0))
    }
    
    // Color shift based on value
    private var dynamicColor: Color {
        if value < 60 {
            return .green
        } else if value < 80 {
            return .yellow
        } else {
            return .red
        }
    }
    
    var body: some View {
        VStack {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: normalizedValue)
                    .stroke(dynamicColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: value)
                
                Text("\(Int(value))%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .frame(width: 60, height: 60)
            
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
