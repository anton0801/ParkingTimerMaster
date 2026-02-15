import Foundation

class DataManager {
    static let shared = DataManager()
    
    private let activeSessionKey = "activeSession"
    private let historyKey = "parkingHistory"
    private let favoritesKey = "favorites"
    
    var activeSession: ParkingSession? {
        get {
            guard let data = UserDefaults.standard.data(forKey: activeSessionKey) else { return nil }
            return try? JSONDecoder().decode(ParkingSession.self, from: data)
        }
        set {
            guard let value = newValue else {
                UserDefaults.standard.removeObject(forKey: activeSessionKey)
                return
            }
            let data = try? JSONEncoder().encode(value)
            UserDefaults.standard.set(data, forKey: activeSessionKey)
        }
    }
    
    var history: [ParkingSession] {
        get {
            guard let data = UserDefaults.standard.data(forKey: historyKey) else { return [] }
            return (try? JSONDecoder().decode([ParkingSession].self, from: data)) ?? []
        }
        set {
            let data = try? JSONEncoder().encode(newValue)
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    
    var favorites: [FavoriteZone] {
        get {
            guard let data = UserDefaults.standard.data(forKey: favoritesKey) else { return [] }
            return (try? JSONDecoder().decode([FavoriteZone].self, from: data)) ?? []
        }
        set {
            let data = try? JSONEncoder().encode(newValue)
            UserDefaults.standard.set(data, forKey: favoritesKey)
        }
    }
}
