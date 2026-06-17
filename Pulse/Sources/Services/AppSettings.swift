import Foundation
import SwiftUI

// MARK: - AppSettings

@MainActor
@Observable
final class AppSettings {
    static let shared = AppSettings()
    
    // Default to true
    var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: "launchAtLogin")
        }
    }
    
    var showInMenuBar: Bool {
        didSet {
            UserDefaults.standard.set(showInMenuBar, forKey: "showInMenuBar")
        }
    }
    
    var pollingInterval: Double {
        didSet {
            UserDefaults.standard.set(pollingInterval, forKey: "pollingInterval")
        }
    }
    
    private init() {
        // Load existing or set defaults
        let defaults = UserDefaults.standard
        
        if defaults.object(forKey: "launchAtLogin") == nil {
            defaults.set(false, forKey: "launchAtLogin")
        }
        self.launchAtLogin = defaults.bool(forKey: "launchAtLogin")
        
        if defaults.object(forKey: "showInMenuBar") == nil {
            defaults.set(true, forKey: "showInMenuBar")
        }
        self.showInMenuBar = defaults.bool(forKey: "showInMenuBar")
        
        if defaults.object(forKey: "pollingInterval") == nil {
            defaults.set(1.0, forKey: "pollingInterval")
        }
        self.pollingInterval = defaults.double(forKey: "pollingInterval")
    }
}
