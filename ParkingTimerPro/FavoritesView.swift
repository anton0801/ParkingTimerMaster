import SwiftUI

struct FavoritesView: View {
    @State private var favorites: [FavoriteZone] = DataManager.shared.favorites
    @State private var showAddFavorite = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.asphaltBlack.ignoresSafeArea()
                
                List {
                    ForEach(favorites) { zone in
                        FavoriteTileView(zone: zone)
                    }
                }
                .listStyle(.plain)
                .background(Color.asphaltBlack)
            }
            .navigationTitle("Favorite Zones")
            .toolbar {
                Button("Add") {
                    showAddFavorite = true
                }
            }
            .sheet(isPresented: $showAddFavorite) {
                AddFavoriteView(onAdd: { newZone in
                    favorites.append(newZone)
                    DataManager.shared.favorites = favorites
                })
            }
            .onAppear {
                favorites = DataManager.shared.favorites
            }
        }
    }
}

struct FavoriteTileView: View {
    let zone: FavoriteZone
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(zone.name)
                .foregroundColor(.purpleNeon)
            Text(zone.address)
            Text("Zone: \(zone.zone)")
            Text("Default Time: \(Int(zone.defaultDuration / 60)) min")
            Button("Start") {
                // Start timer with this zone
                let session = ParkingSession(
                    startDate: Date(),
                    duration: zone.defaultDuration,
                    location: zone.address,
                    zone: zone.zone,
                    hourlyCost: zone.hourlyCost,
                    category: zone.name
                )
                DataManager.shared.activeSession = session
            }
            .buttonStyle(NeonButtonStyle(color: .goldenNeon, size: .normal))
        }
        .padding()
        .background(Color.metal.opacity(0.2))
        .cornerRadius(10)
        .shadow(color: zone.color, radius: 5)
        .overlay(
            Image(systemName: "leaf") // Feather engraving
                .foregroundColor(.whiteGlare.opacity(0.1))
                .font(.title)
                .offset(x: 100, y: 50)
        )
    }
}

struct AddFavoriteView: View {
    @State private var name = ""
    @State private var address = ""
    @State private var zone = ""
    @State private var defaultDuration: TimeInterval = 3600
    @State private var hourlyCost: Double?
    let onAdd: (FavoriteZone) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Name", text: $name)
                TextField("Address", text: $address)
                TextField("Zone", text: $zone)
                // Duration picker (simplified)
                Stepper("Default Minutes: \(Int(defaultDuration / 60))", value: $defaultDuration, in: 900...7200, step: 300)
                TextField("Hourly Cost", value: $hourlyCost, format: .number)
            }
            .navigationTitle("Add Favorite")
            .toolbar {
                Button("Save") {
                    let newZone = FavoriteZone(name: name, address: address, zone: zone, defaultDuration: defaultDuration, hourlyCost: hourlyCost)
                    onAdd(newZone)
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    FavoritesView()
}
