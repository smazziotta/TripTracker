import SwiftUI

struct ContentView: View {
    @EnvironmentObject var tripManager: TripManager
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TripListView()
                .tabItem {
                    Label("Trips", systemImage: "list.bullet")
                }
                .tag(0)

            LiveMapView()
                .tabItem {
                    Label("Track", systemImage: "location.fill")
                }
                .tag(1)
        }
    }
}

struct TripListView: View {
    @EnvironmentObject var tripManager: TripManager
    @State private var showingNewTripSheet = false
    @State private var newTripName = ""

    var body: some View {
        NavigationView {
            List {
                if let currentTrip = tripManager.currentTrip {
                    Section(header: Text("Active Trip")) {
                        TripRow(trip: currentTrip)
                            .swipeActions {
                                Button(role: .destructive) {
                                    tripManager.endCurrentTrip()
                                } label: {
                                    Label("End", systemImage: "stop.fill")
                                }
                            }
                    }
                }

                if !tripManager.trips.filter({ !$0.isActive }).isEmpty {
                    Section(header: Text("Past Trips")) {
                        ForEach(tripManager.trips.filter { !$0.isActive }) { trip in
                            NavigationLink(destination: TripDetailView(trip: trip)) {
                                TripRow(trip: trip)
                            }
                        }
                        .onDelete(perform: deleteTrips)
                    }
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewTripSheet = true }) {
                        Image(systemName: "plus")
                    }
                    .disabled(tripManager.currentTrip != nil)
                }
            }
            .sheet(isPresented: $showingNewTripSheet) {
                NewTripSheet(isPresented: $showingNewTripSheet, newTripName: $newTripName, onStart: {
                    if !newTripName.isEmpty {
                        tripManager.startNewTrip(name: newTripName)
                        newTripName = ""
                    }
                })
            }
        }
    }

    private func deleteTrips(at offsets: IndexSet) {
        let inactiveTrips = tripManager.trips.filter { !$0.isActive }
        for index in offsets {
            tripManager.deleteTrip(inactiveTrips[index])
        }
    }
}

struct TripRow: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(trip.name)
                    .font(.headline)
                if trip.isActive {
                    Image(systemName: "circle.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
            Text(formatDate(trip.startDate))
                .font(.subheadline)
                .foregroundColor(.secondary)
            HStack {
                Label(formatDistance(trip.distance), systemImage: "road.lanes")
                    .font(.caption)
                if let duration = trip.duration {
                    Label(formatDuration(duration), systemImage: "clock")
                        .font(.caption)
                } else {
                    Label("In progress", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func formatDistance(_ distance: Double) -> String {
        let km = distance / 1000
        return String(format: "%.2f km", km)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%dm", minutes)
        }
    }
}

struct NewTripSheet: View {
    @Binding var isPresented: Bool
    @Binding var newTripName: String
    let onStart: () -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Trip Details")) {
                    TextField("Trip name", text: $newTripName)
                }
                Section {
                    Button("Start Tracking") {
                        onStart()
                        isPresented = false
                    }
                    .disabled(newTripName.isEmpty)
                }
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                        newTripName = ""
                    }
                }
            }
        }
    }
}

struct TripDetailView: View {
    let trip: Trip

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                MapView(trip: trip)
                    .frame(height: 300)
                    .cornerRadius(12)
                    .padding(.horizontal)

                VStack(spacing: 16) {
                    HStack {
                        StatBox(title: "Distance", value: formatDistance(trip.distance), icon: "road.lanes")
                        StatBox(title: "Duration", value: formatDuration(trip.duration ?? 0), icon: "clock")
                    }
                    HStack {
                        StatBox(title: "Start", value: formatTime(trip.startDate), icon: "play.fill")
                        StatBox(title: "End", value: trip.endDate != nil ? formatTime(trip.endDate!) : "Active", icon: "stop.fill")
                    }
                    StatBox(title: "Data Points", value: "\(trip.locations.count)", icon: "point.3.connected.trianglepath.dotted")
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func formatDistance(_ distance: Double) -> String {
        let km = distance / 1000
        return String(format: "%.2f km", km)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        return String(format: "%dh %dm", hours, minutes)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
