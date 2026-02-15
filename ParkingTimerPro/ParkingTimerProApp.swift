
import SwiftUI

@main
struct ParkingTimerProApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

extension Color {
    static let goldenNeon = Color(hex: "#FFD84A")
    static let orangeAccent = Color(hex: "#FF8A00")
    static let purpleNeon = Color(hex: "#6B4CFF")
    static let turquoise = Color(hex: "#3ED4C9")
    static let asphaltBlack = Color(hex: "#1E1E1E")
    static let whiteGlare = Color.white
    static let metal = Color(hex: "#C8C8C8")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct NeonButtonStyle: ButtonStyle {
    let color: Color
    let size: Size
    
    enum Size {
        case normal, small
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(size == .small ? 8 : 16)
            .background(
                LinearGradient(gradient: Gradient(colors: [color, color.opacity(0.7)]), startPoint: .top, endPoint: .bottom)
            )
            .foregroundColor(.asphaltBlack)
            .cornerRadius(10)
            .shadow(color: color, radius: 5, x: 0, y: 0)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}
