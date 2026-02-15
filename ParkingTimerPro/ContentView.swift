
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            MainScreenView()
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "star")
                }
        }
        .accentColor(.goldenNeon)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
