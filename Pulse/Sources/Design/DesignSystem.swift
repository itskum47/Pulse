import SwiftUI

/// Core design system tokens for Pulse.
/// Maintains consistency across the application UI and defines the visual language.
enum DesignSystem {
    
    /// Color palette for the application
    enum Colors {
        static let background = Color.black.opacity(0.8)
        static let cardBackground = Color.white.opacity(0.05)
        static let cardBorder = Color.white.opacity(0.1)
        
        static let primaryText = Color.primary
        static let secondaryText = Color.secondary
        static let tertiaryText = Color(nsColor: .tertiaryLabelColor)
        
        static let accent = Color.cyan
        static let warning = Color.orange
        static let critical = Color.red
        static let success = Color.green
        
        /// Heat indicators
        static let heatLow = Color.yellow
        static let heatMedium = Color.orange
        static let heatHigh = Color.red
    }
    
    /// Typography styles
    enum Typography {
        static let header = Font.system(size: 15, weight: .bold, design: .rounded)
        static let subheader = Font.system(size: 13, weight: .semibold)
        static let body = Font.system(size: 12, weight: .regular)
        static let caption = Font.system(size: 11, weight: .regular)
        static let micro = Font.system(size: 9, weight: .medium)
        
        static let monoValue = Font.system(size: 14, weight: .medium, design: .monospaced)
    }
    
    /// Standardized dimensions and spacing
    enum Dimensions {
        static let cardCornerRadius: CGFloat = 10
        static let paddingSmall: CGFloat = 8
        static let paddingMedium: CGFloat = 12
        static let paddingLarge: CGFloat = 16
        
        static let compactWidth: CGFloat = 380
        static let compactHeight: CGFloat = 650
        
        static let expandedWidth: CGFloat = 500
        static let expandedHeight: CGFloat = 850
    }
}
