import Foundation

/// Feature flags for modular feature toggling.
/// Enables/disables features independently for dual distribution (App Store vs DMG)
/// and incremental development.
enum FeatureFlags {
    // MARK: - Core Features
    static let systemHealthGauges = true      // Phase 2
    static let networkMonitor = true          // Phase 3
    static let runningApplications = true     // Phase 4
    static let heatContributors = true        // Phase 5
    static let diagnosticsEngine = true       // Phase 6
    static let powerMode = true               // Phase 7
    static let metricsStorage = true          // Phase 8

    // MARK: - UI Features
    static let liveMenuBarStats = true        // Phase 2 (SHELL-02)
    static let glassmorphism = true           // Phase 9
    static let compactExpandedMode = true     // Phase 9

    // MARK: - Distribution-Specific
    static let privilegedActions = false      // DMG-only features (force quit, deep cleaning)
    static let advancedSensors = false        // powermetrics / IOKit SMC (DMG-only)

    // MARK: - Debug / Development
    static let selfMonitoring = false         // OBS-01: Pulse's own resource usage
    static let debugMode = false              // Extra logging, performance overlay
}
