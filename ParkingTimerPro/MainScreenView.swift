import SwiftUI

struct MainScreenView: View {
    @State private var remainingTime: TimeInterval = 0
    @State private var isActive = false
    @State private var showSetTimer = false
    @State private var showNoteEditor = false
    @State private var note: String = ""
    @State private var flashOpacity: Double = 0
    @State private var showPawWarning = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var activeSession: ParkingSession? {
        DataManager.shared.activeSession
    }
    
    var progress: Double {
        guard let session = activeSession else { return 0 }
        return max(0, min(1, remainingTime / session.duration))
    }
    
    var formattedTime: String {
        let minutes = Int(remainingTime) / 60
        let seconds = Int(remainingTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.asphaltBlack.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Circular Timer
                    ZStack {
                        Circle()
                            .stroke(Color.metal, lineWidth: 4)
                            .frame(width: 250, height: 250)
                            .shadow(color: .whiteGlare.opacity(0.2), radius: 10)
                        
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                LinearGradient(gradient: Gradient(colors: [.goldenNeon, .orangeAccent]), startPoint: .topLeading, endPoint: .bottomTrailing),
                                style: StrokeStyle(lineWidth: 20, lineCap: .round)
                            )
                            .frame(width: 230, height: 230)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: progress)
                            .overlay(
                                Text(formattedTime)
                                    .font(.system(size: 60, weight: .bold, design: .monospaced))
                                    .foregroundColor(.turquoise)
                                    .shadow(color: .turquoise, radius: 5, x: 0, y: 0)
                            )
                            .overlay(
                                Image(systemName: "leaf") // Placeholder for feather
                                    .font(.largeTitle)
                                    .foregroundColor(.whiteGlare.opacity(0.1))
                                    .offset(y: 100)
                            )
                        
                        // Flash animation every 30 seconds
                        Circle()
                            .stroke(Color.whiteGlare, lineWidth: 20)
                            .frame(width: 230, height: 230)
                            .opacity(flashOpacity)
                    }
                    .onReceive(timer) { _ in
                        updateTimer()
                    }
                    
                    // Parking Info
                    if let session = activeSession {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Location: \(session.location)")
                                .foregroundColor(.white)
                            Text("Zone: \(session.zone)")
                                .foregroundColor(.white)
                            if let cost = session.hourlyCost {
                                Text("Hourly Cost: $\(cost, specifier: "%.2f")")
                                    .foregroundColor(.white)
                            }
                            Text("End Time: \(session.endDate, style: .time)")
                                .foregroundColor(.white)
                            Button("Add Note") {
                                note = session.note ?? ""
                                showNoteEditor = true
                            }
                            .foregroundColor(.turquoise)
                        }
                        .padding()
                        .background(Color.metal.opacity(0.2))
                        .cornerRadius(10)
                    }
                    
                    // Control Buttons
                    HStack(spacing: 20) {
                        Button("Extend") {
                            // Logic to extend
                            if var session = activeSession {
                                session.duration += 3600 // +1 hour
                                remainingTime += 3600
                                DataManager.shared.activeSession = session
                            }
                        }
                        .buttonStyle(NeonButtonStyle(color: .goldenNeon, size: .normal))
                        
                        Button("Stop") {
                            completeSession()
                        }
                        .buttonStyle(NeonButtonStyle(color: .orangeAccent, size: .normal))
                        
                        Button("Edit Duration") {
                            showSetTimer = true
                        }
                        .buttonStyle(NeonButtonStyle(color: .turquoise, size: .small))
                    }
                    
                    // Paw warning in last 5 min
                    if showPawWarning {
                        Image(systemName: "pawprint") // Placeholder for paw
                            .font(.largeTitle)
                            .foregroundColor(.orangeAccent)
                            .transition(.scale)
                    }
                }
                .padding()
            }
            .navigationTitle("Parking Timer")
            .sheet(isPresented: $showSetTimer) {
                SetTimerView(onStart: { newSession in
                    startTimer(with: newSession)
                })
            }
            .sheet(isPresented: $showNoteEditor) {
                TextEditor(text: $note)
                    .padding()
                    .background(Color.asphaltBlack)
                    .onDisappear {
                        if var session = activeSession {
                            session.note = note
                            DataManager.shared.activeSession = session
                        }
                    }
            }
        }
        .onAppear {
            loadActiveSession()
        }
    }
    
    private func updateTimer() {
        guard let session = activeSession else { return }
        remainingTime = max(0, session.endDate.timeIntervalSinceNow)
        
        if remainingTime <= 0 {
            completeSession()
        }
        
        // Flash every 30 seconds
        if Int(Date().timeIntervalSince1970) % 30 == 0 {
            withAnimation(.easeInOut(duration: 0.5)) {
                flashOpacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    flashOpacity = 0
                }
            }
        }
        
        // Paw warning
        showPawWarning = remainingTime <= 300
    }
    
    private func loadActiveSession() {
        if let session = activeSession {
            remainingTime = session.endDate.timeIntervalSinceNow
            isActive = true
        }
    }
    
    private func startTimer(with session: ParkingSession) {
        DataManager.shared.activeSession = session
        remainingTime = session.duration
        isActive = true
    }
    
    private func completeSession() {
        if let session = activeSession {
            var completed = session
            completed.duration = completed.endDate.timeIntervalSince(completed.startDate) // Actual duration
            DataManager.shared.history.append(completed)
            DataManager.shared.activeSession = nil
        }
        remainingTime = 0
        isActive = false
    }
}

#Preview {
    MainScreenView()
}
