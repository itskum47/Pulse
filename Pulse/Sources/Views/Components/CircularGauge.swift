import SwiftUI

struct CircularGauge: View {
    let title: String
    let value: Double // 0.0 to 100.0 (or percentage)
    let color: Color
    
    // Scale value to 0.0 - 1.0 for the stroke trim
    private var normalizedValue: Double {
        max(0, min(1, value / 100.0))
    }
    
    var body: some View {
        VStack {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 12)
                
                Circle()
                    .trim(from: 0, to: normalizedValue)
                    .stroke(color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: value)
                
                VStack(spacing: -2) {
                    HStack(alignment: .top, spacing: 0) {
                        Text("\(Int(value))")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                        Text("%")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .padding(.top, 2)
                    }
                    Text(title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 120, height: 120)
            
            Text("2.6 GHz") // Placeholder for clock speed as per mockup
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(String(format: "%.1f%%", value))
    }
}
