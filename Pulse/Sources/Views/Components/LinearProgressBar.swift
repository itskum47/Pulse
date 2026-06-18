import SwiftUI

struct LinearProgressBar: View {
    let title: String
    let value: Double // 0.0 to 1.0
    let valueText: String
    let icon: String
    let color: Color
    var sparklineData: [Double]? = nil
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    if let sparkline = sparklineData, !sparkline.isEmpty {
                        SparklineView(data: sparkline, color: color, lineWidth: 1.5)
                            .frame(width: 30, height: 12)
                            .padding(.trailing, 4)
                    }
                    Text(valueText)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(color)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(color)
                            .frame(width: max(0, min(geometry.size.width * CGFloat(value), geometry.size.width)), height: 6)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: value)
                    }
                }
                .frame(height: 6)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(valueText)
    }
}
