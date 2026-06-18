import SwiftUI

enum SidebarItem: String, CaseIterable {
    case overview = "Overview"
    case heatContributors = "Heat Contributors"
    case runningApps = "Running Apps"
    case diagnostics = "Diagnostics"
    case powerMode = "Power Mode"
    case network = "Network"
    case battery = "Battery"
    case settings = "Settings"
    
    var iconName: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .heatContributors: return "flame.fill"
        case .runningApps: return "macwindow"
        case .diagnostics: return "waveform.path.ecg"
        case .powerMode: return "bolt.fill"
        case .network: return "wifi"
        case .battery: return "battery.100"
        case .settings: return "gearshape"
        }
    }
}

struct SidebarView: View {
    @Binding var selection: SidebarItem
    let systemUptime: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Logo Header
            HStack(spacing: 8) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23)) // #FF3B3B
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Pulse")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("System Monitor")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 24)
            
            // Navigation Items
            ScrollView(showsIndicators: false) {
                VStack(spacing: 2) {
                    ForEach(SidebarItem.allCases, id: \.self) { item in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selection = item
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.system(size: 14))
                                    .frame(width: 20, alignment: .center)
                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: .medium))
                                Spacer()
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .contentShape(Rectangle())
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(selection == item ? Color(red: 1.0, green: 0.23, blue: 0.23).opacity(0.15) : Color.clear)
                            )
                            .foregroundStyle(selection == item ? Color.primary : Color.secondary)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 12)
                    }
                }
            }
            
            Spacer()
            
            // Bottom Widgets
            VStack(spacing: 16) {
                // System Uptime Widget
                VStack(alignment: .leading, spacing: 6) {
                    Text("System Uptime")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        Text(systemUptime)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                        Circle()
                            .fill(Color(red: 1.0, green: 0.23, blue: 0.23))
                            .frame(width: 6, height: 6)
                    }
                    
                    // Tiny sparkline mockup
                    HStack(spacing: 2) {
                        ForEach(0..<20, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color(red: 1.0, green: 0.23, blue: 0.23).opacity(0.8))
                                .frame(width: 3, height: CGFloat.random(in: 4...20))
                        }
                    }
                    .frame(height: 24, alignment: .bottom)
                    .padding(.top, 4)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.03))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.08), lineWidth: 0.5))
                .padding(.horizontal, 12)
                
                // Feedback Button
                Button(action: { /* action */ }) {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 12))
                        Text("Give Feedback")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.bottom, 20)
            }
        }
        .frame(width: 220)
        .fixedSize(horizontal: true, vertical: false)
        .background(Color(red: 11/255.0, green: 13/255.0, blue: 17/255.0))
        // divider
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 1),
            alignment: .trailing
        )
    }
}
