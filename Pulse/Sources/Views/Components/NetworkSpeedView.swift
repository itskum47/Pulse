import SwiftUI

struct NetworkSpeedView: View {
    let uploadText: String
    let downloadText: String
    let isOffline: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Status Indicator
            Circle()
                .fill(isOffline ? Color.red : Color.green)
                .frame(width: 8, height: 8)
            
            // Speeds
            HStack(spacing: 20) {
                // Download
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down")
                        .font(.caption2)
                        .foregroundStyle(.blue)
                    Text(downloadText)
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(.primary)
                }
                
                // Upload
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up")
                        .font(.caption2)
                        .foregroundStyle(.purple)
                    Text(uploadText)
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(.primary)
                }
            }
        }
    }
}
