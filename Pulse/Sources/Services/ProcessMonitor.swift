import Foundation

actor ProcessMonitor: SystemMonitor {
    private let provider: ProcessProvider
    private var isRunning = false
    private var interval: TimeInterval = 3.0 // Poll less frequently for processes
    
    private let updateCallback: @Sendable @MainActor ([AppProcess]) -> Void
    
    init(
        provider: ProcessProvider = ProcessProviderImpl(),
        updateCallback: @escaping @Sendable @MainActor ([AppProcess]) -> Void
    ) {
        self.provider = provider
        self.updateCallback = updateCallback
    }
    
    func start() async {
        guard !isRunning else { return }
        isRunning = true
        await pollLoop()
    }
    
    func stop() async {
        isRunning = false
    }
    
    func setPollingInterval(_ interval: TimeInterval) async {
        self.interval = interval
    }
    
    private func pollLoop() async {
        while isRunning {
            if let processes = try? provider.getRunningProcesses() {
                await MainActor.run {
                    updateCallback(processes)
                }
            }
            
            do {
                try await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            } catch {
                break
            }
        }
    }
}
