import SwiftUI

struct SparklineView: View {
    let data: [Double]
    let color: Color
    let lineWidth: CGFloat
    
    init(data: [Double], color: Color = .blue, lineWidth: CGFloat = 2) {
        self.data = data
        self.color = color
        self.lineWidth = lineWidth
    }
    
    var body: some View {
        GeometryReader { geometry in
            if data.isEmpty {
                EmptyView()
            } else {
                Path { path in
                    let maxVal = data.max() ?? 1
                    let minVal = data.min() ?? 0
                    let range = maxVal - minVal == 0 ? 1 : maxVal - minVal
                    
                    let width = geometry.size.width
                    let height = geometry.size.height
                    
                    let step = width / CGFloat(data.count > 1 ? data.count - 1 : 1)
                    
                    for (index, value) in data.enumerated() {
                        let x = CGFloat(index) * step
                        let normalizedY = CGFloat((value - minVal) / range)
                        let y = height - (normalizedY * height)
                        
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
        }
    }
}
