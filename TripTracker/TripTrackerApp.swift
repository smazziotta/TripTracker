import SwiftUI

@main
struct TripTrackerApp: App {
    @StateObject private var tripManager = TripManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(tripManager)
        }
    }
}
