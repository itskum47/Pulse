import SwiftUI

struct PowerModeCard: View {
    @Bindable var viewModel: DashboardViewModel
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(Color(red: 1.0, green: 0.23, blue: 0.23))
                    Text("Power Mode")
                        .font(.system(size: 14, weight: .semibold))
                }
                
                VStack(spacing: 12) {
                    ToggleRow(title: "Keep Awake", icon: "cup.and.saucer.fill", isOn: Binding(get: { viewModel.keepAwake }, set: { _ in viewModel.togglePowerMode(.keepAwake) }))
                    ToggleRow(title: "Display Awake", icon: "display", isOn: Binding(get: { viewModel.screenSleep }, set: { _ in viewModel.togglePowerMode(.screenSleep) }))
                    ToggleRow(title: "Lid Closed", icon: "macbook.and.iphone", isOn: Binding(get: { viewModel.lidClosedRun }, set: { _ in viewModel.togglePowerMode(.lidClosedRun) }))
                    ToggleRow(title: "Prevent Sleep", icon: "moon.fill", isOn: Binding(get: { viewModel.preventSleep }, set: { _ in viewModel.togglePowerMode(.preventSleep) }))
                }
            }
        }
    }
}

struct ToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .frame(width: 20)
                .foregroundStyle(isOn ? Color(red: 1.0, green: 0.23, blue: 0.23) : .secondary)
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isOn ? .primary : .secondary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(.switch)
                .tint(Color(red: 1.0, green: 0.23, blue: 0.23))
                .scaleEffect(0.8)
                .padding(.trailing, -4)
        }
    }
}
