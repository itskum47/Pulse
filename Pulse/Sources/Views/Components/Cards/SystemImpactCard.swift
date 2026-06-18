import SwiftUI

struct SystemImpactCard: View {
    let topProcesses: [(name: String, cpu: Double, memoryMB: Double)]
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "desktopcomputer")
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                    Text("System Impact")
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Button(action: {}) {
                        Text("Manage")
                            .font(.system(size: 11, weight: .medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                }
                
                HStack {
                    Text("Running Apps")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer()
                    Text("CPU%")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 50, alignment: .trailing)
                    Text("Memory")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 65, alignment: .trailing)
                }
                
                VStack(spacing: 12) {
                    ForEach(topProcesses.indices, id: \.self) { index in
                        HStack {
                            Image(systemName: "app.fill")
                                .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                            Text(topProcesses[index].name)
                                .font(.system(size: 13))
                                .lineLimit(1)
                            Spacer()
                            Text(String(format: "%.1f%%", topProcesses[index].cpu))
                                .font(.system(size: 12, weight: .medium))
                                .lineLimit(1)
                                .frame(width: 50, alignment: .trailing)
                            Text(String(format: "%.0f MB", topProcesses[index].memoryMB))
                                .font(.system(size: 12, weight: .medium))
                                .lineLimit(1)
                                .frame(width: 65, alignment: .trailing)
                            Button(action: {}) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .frame(minWidth: 320, maxWidth: .infinity)
    }
}
