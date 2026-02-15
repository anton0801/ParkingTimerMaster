import Foundation

struct ParkingSession: Identifiable, Codable {
    let id: UUID = UUID()
    var startDate: Date
    var duration: TimeInterval // in seconds
    var location: String
    var zone: String
    var hourlyCost: Double?
    var category: String
    var note: String?
    
    var endDate: Date {
        startDate.addingTimeInterval(duration)
    }
    
    var totalCost: Double? {
        guard let hourlyCost = hourlyCost else { return nil }
        return hourlyCost * (duration / 3600)
    }
}
