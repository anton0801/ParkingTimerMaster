import SwiftUI

struct SetTimerView: View {
    @State private var hours: Int = 0
    @State private var minutes: Int = 30
    @State private var hourlyCost: Double?
    @State private var zone = ""
    @State private var location = ""
    @State private var category = "Other"
    let onStart: (ParkingSession) -> Void
    @Environment(\.dismiss) var dismiss
    
    var duration: TimeInterval {
        TimeInterval((hours * 60 + minutes) * 60)
    }
    
    var body: some View {
        ZStack {
            Color.asphaltBlack.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Wheel pickers
                HStack {
                    Picker("Hours", selection: $hours) {
                        ForEach(0..<24) { Text("\($0) h") }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()
                    
                    Picker("Minutes", selection: $minutes) {
                        ForEach(0..<60, id: \.self) { Text("\($0) m") }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()
                }
                .foregroundColor(.turquoise)
                .shadow(color: .turquoise, radius: 5)
                
                // Presets
                HStack {
                    Button("15 min") { minutes = 15; hours = 0 }
                        .buttonStyle(NeonButtonStyle(color: .turquoise, size: .small))
                    Button("30 min") { minutes = 30; hours = 0 }
                        .buttonStyle(NeonButtonStyle(color: .turquoise, size: .small))
                    Button("1 hour") { minutes = 0; hours = 1 }
                        .buttonStyle(NeonButtonStyle(color: .turquoise, size: .small))
                    Button("2 hours") { minutes = 0; hours = 2 }
                        .buttonStyle(NeonButtonStyle(color: .turquoise, size: .small))
                }
                
                TextField("Hourly Cost", value: $hourlyCost, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .foregroundColor(.white)
                
                TextField("Zone", text: $zone)
                    .textFieldStyle(.roundedBorder)
                    .foregroundColor(.white)
                
                TextField("Location", text: $location)
                    .textFieldStyle(.roundedBorder)
                    .foregroundColor(.white)
                
                Picker("Category", selection: $category) {
                    Text("Work").tag("Work")
                    Text("Home").tag("Home")
                    Text("Center").tag("Center")
                    Text("Mall").tag("Mall")
                }
                .pickerStyle(.segmented)
                
                Button("Start") {
                    let session = ParkingSession(
                        startDate: Date(),
                        duration: duration,
                        location: location,
                        zone: zone,
                        hourlyCost: hourlyCost,
                        category: category
                    )
                    onStart(session)
                    dismiss()
                }
                .buttonStyle(NeonButtonStyle(color: .goldenNeon, size: .normal))
                .overlay(
                    Image(systemName: "leaf")
                        .foregroundColor(.whiteGlare.opacity(0.5))
                        .scaleEffect(0.5)
                        .transition(.opacity)
                        .animation(.easeInOut, value: UUID())
                )
            }
            .padding()
        }
    }
}

