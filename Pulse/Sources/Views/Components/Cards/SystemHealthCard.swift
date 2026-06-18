import SwiftUI

struct SystemHealthCard: View {
    let healthScore: Int
    
    var statusText: String {
        switch healthScore {
        case 90...100: return "Excellent"
        case 70...89: return "Good"
        case 50...69: return "Fair"
        default: return "Attention Needed"
        }
    }
    
    var recommendationText: String {
        switch healthScore {
        case 90...100: return "Your Mac is running perfectly.\nNo action needed."
        case 70...89: return "System is stable. Consider closing a few background apps."
        case 50...69: return "Heavy load detected. Clean cache or cool down system."
        default: return "Critical thermal/memory pressure. Reduce load immediately."
        }
    }
    
    var body: some View {
        GlassCard {
            HStack(spacing: 20) {
                // Left text
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Text("System Health")
                            .lineLimit(1)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Image(systemName: "info.circle")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text("\(healthScore)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .fixedSize()
                        Text("/100")
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                            .fixedSize()
                    }
                    .fixedSize(horizontal: true, vertical: false)
                    
                    Text(statusText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                        .lineLimit(1)
                    
                    Text(recommendationText)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Right large circular gauge
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 12)
                        .frame(width: 100, height: 100)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(healthScore) / 100.0)
                        .stroke(Color(red: 1.0, green: 0.23, blue: 0.23), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 100, height: 100)
                        .shadow(color: Color(red: 1.0, green: 0.23, blue: 0.23).opacity(0.6), radius: 10)
                    
                    Image(systemName: "heart.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                }
                .padding(.trailing, 10)
            }
        }
    }
}
