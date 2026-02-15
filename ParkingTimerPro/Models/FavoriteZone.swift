import Foundation
import SwiftUI

struct FavoriteZone: Identifiable, Codable {
    let id: UUID = UUID()
    var name: String
    var address: String
    var zone: String
    var defaultDuration: TimeInterval // in seconds
    var hourlyCost: Double?
    var colorHex: String = "#6B4CFF"
    
    var color: Color {
        Color(hex: colorHex)
    }
}
