import SwiftUI
import AppKit

@MainActor
@Observable
final class ProcessViewModel {
    var processes: [AppProcess] = []
    var searchText: String = ""
    var sortOrder: SortOrder = .memory
    
    enum SortOrder: String, CaseIterable, Identifiable {
        case memory = "Memory"
        case cpu = "CPU"
        case name = "Name"
        var id: String { self.rawValue }
    }
    
    var filteredAndSortedProcesses: [AppProcess] {
        let filtered = searchText.isEmpty ? processes : processes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        return filtered.sorted { p1, p2 in
            switch sortOrder {
            case .memory:
                return p1.memoryBytes > p2.memoryBytes
            case .cpu:
                return p1.cpuUsage > p2.cpuUsage
            case .name:
                return p1.name.localizedCompare(p2.name) == .orderedAscending
            }
        }
    }
    
    private var monitor: ProcessMonitor?
    
    init() {
        monitor = ProcessMonitor(updateCallback: { [weak self] newProcesses in
            self?.processes = newProcesses
        })
    }
    
    @MainActor
    func startMonitoring() async {
        await monitor?.start()
    }
    
    @MainActor
    func stopMonitoring() async {
        await monitor?.stop()
    }
    
    func formatMemory(_ bytes: UInt64) -> String {
        let mb = Double(bytes) / (1024 * 1024)
        if mb > 1024 {
            let gb = mb / 1024
            return String(format: "%.1f GB", gb)
        }
        return String(format: "%.0f MB", mb)
    }
    
    func quitApp(_ process: AppProcess) {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.processIdentifier == process.id }) {
            app.terminate()
        }
    }
    
    func forceQuitApp(_ process: AppProcess) {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.processIdentifier == process.id }) {
            app.forceTerminate()
        }
    }
    
    func revealInFinder(_ process: AppProcess) {
        if let url = process.bundleURL {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        }
    }
}
