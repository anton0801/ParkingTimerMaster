import SwiftUI

struct HistoryView: View {
    @State private var history: [ParkingSession] = DataManager.shared.history
    @State private var filterDate: Date? = nil
    @State private var filterDuration: TimeInterval? = nil
    @State private var filterCost: Double? = nil
    @State private var filterCategory: String? = nil
    
    var filteredHistory: [ParkingSession] {
        history.filter { session in
            var matches = true
            if let date = filterDate {
                matches = matches && Calendar.current.isDate(session.startDate, inSameDayAs: date)
            }
            if let duration = filterDuration {
                matches = matches && session.duration == duration
            }
            if let cost = filterCost {
                matches = matches && session.totalCost == cost
            }
            if let category = filterCategory {
                matches = matches && session.category == category
            }
            return matches
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.asphaltBlack.ignoresSafeArea()
                
                List {
                    ForEach(filteredHistory) { session in
                        HistoryCardView(session: session)
                            .swipeActions(edge: .leading) {
                                Button("Repeat") {
                                    repeatSession(session)
                                }
                                .tint(.turquoise)
                            }
                            .swipeActions(edge: .trailing) {
                                Button("Delete", role: .destructive) {
                                    deleteSession(session)
                                }
                            }
                    }
                }
                .listStyle(.plain)
                .background(Color.asphaltBlack)
            }
            .navigationTitle("Parking History")
            .toolbar {
                Menu("Filters") {
                    // Filter options (simplified)
                    DatePicker("Date", selection: Binding(get: { filterDate ?? Date() }, set: { filterDate = $0 }), displayedComponents: .date)
                    // Add more filters as needed
                }
            }
            .onAppear {
                history = DataManager.shared.history
            }
        }
    }
    
    private func deleteSession(_ session: ParkingSession) {
        if let index = history.firstIndex(where: { $0.id == session.id }) {
            history.remove(at: index)
            DataManager.shared.history = history
        }
    }
    
    private func repeatSession(_ session: ParkingSession) {
        var newSession = session
        newSession.startDate = Date()
        DataManager.shared.activeSession = newSession
    }
}

struct HistoryCardView: View {
    let session: ParkingSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(session.startDate, style: .date)
                .foregroundColor(.purpleNeon)
            Text("Duration: \(Int(session.duration / 60)) min")
            if let cost = session.totalCost {
                Text("Cost: $\(cost, specifier: "%.2f")")
            }
            Text("Location: \(session.location)")
            Text("Category: \(session.category)")
            Image(systemName: "pawprint.fill") // Paw mark
                .font(.caption)
                .foregroundColor(.orangeAccent)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding()
        .background(Color.metal.opacity(0.2))
        .cornerRadius(10)
        .overlay(
            Image(systemName: "leaf") // Feather decor
                .foregroundColor(.whiteGlare.opacity(0.05))
                .font(.largeTitle)
        )
    }
}

#Preview {
    HistoryView()
}
