import SwiftUI

struct QuickActionsCard: View {
    let viewModel: DashboardViewModel
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Quick Actions")
                    .font(.system(size: 14, weight: .semibold))
                
                HStack(spacing: 12) {
                    QuickActionButton(title: "Clean Cache", subtitle: "Free up space", icon: "trash", color: .secondary, action: { viewModel.cleanSystem() })
                    QuickActionButton(title: "Reduce Heat", subtitle: "Cool down system", icon: "snowflake", color: .secondary, action: { viewModel.coolLaptop() })
                    QuickActionButton(title: "Performance Check", subtitle: "Run diagnostics", icon: "waveform.path.ecg", color: Color(red: 1.0, green: 0.23, blue: 0.23), action: { viewModel.moreTools() })
                    QuickActionButton(title: "Network Tools", subtitle: "Check connectivity", icon: "network", color: .secondary, action: { viewModel.openNetworkTools() })
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(12)
            .background(Color.white.opacity(0.03))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }
}
