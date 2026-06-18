import SwiftUI

struct HeatContributorsCard: View {
    var topApps: [String] = ["loginwindow", "universalaccessd"]
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                    Text("Heat Contributors")
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Button(action: {}) {
                        Text("Analyze")
                            .font(.system(size: 11, weight: .medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle")
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                    Text("System Running Cool")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                }
                
                Text("Top Background Processes:")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                
                VStack(spacing: 12) {
                    ForEach(topApps.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: "plus.square.fill") // Placeholder for app icon
                                .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23).opacity(0.5))
                            Text(topApps[index])
                                .font(.system(size: 13))
                            Spacer()
                            Text("0.0% CPU")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }
}
