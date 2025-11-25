import SwiftUI
import MapKit

struct MapView: View {
    let trip: Trip
    @State private var region: MKCoordinateRegion

    init(trip: Trip) {
        self.trip = trip
        _region = State(initialValue: Self.calculateRegion(for: trip))
    }

    var body: some View {
        Map(coordinateRegion: .constant(region), annotationItems: trip.locations) { location in
            MapMarker(coordinate: location.coordinate, tint: .blue)
        }
        .overlay(
            TripRouteOverlay(locations: trip.locations)
        )
    }

    private static func calculateRegion(for trip: Trip) -> MKCoordinateRegion {
        guard !trip.locations.isEmpty else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }

        let latitudes = trip.locations.map { $0.latitude }
        let longitudes = trip.locations.map { $0.longitude }

        let minLat = latitudes.min() ?? 0
        let maxLat = latitudes.max() ?? 0
        let minLon = longitudes.min() ?? 0
        let maxLon = longitudes.max() ?? 0

        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLat - minLat) * 1.3, 0.01),
            longitudeDelta: max((maxLon - minLon) * 1.3, 0.01)
        )

        return MKCoordinateRegion(center: center, span: span)
    }
}

struct TripRouteOverlay: View {
    let locations: [TripLocation]

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard locations.count > 1 else { return }

                let coordinates = locations.map { $0.coordinate }
                for (index, coordinate) in coordinates.enumerated() {
                    if index == 0 {
                        path.move(to: convertCoordinate(coordinate, in: geometry.size))
                    } else {
                        path.addLine(to: convertCoordinate(coordinate, in: geometry.size))
                    }
                }
            }
            .stroke(Color.blue, lineWidth: 3)
        }
    }

    private func convertCoordinate(_ coordinate: CLLocationCoordinate2D, in size: CGSize) -> CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }
}

struct LiveMapView: View {
    @EnvironmentObject var tripManager: TripManager
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )

    var body: some View {
        ZStack(alignment: .bottom) {
            if let trip = tripManager.currentTrip {
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: trip.locations) { location in
                    MapMarker(coordinate: location.coordinate, tint: .blue)
                }
                .ignoresSafeArea()
                .onAppear {
                    if let lastLocation = trip.locations.last {
                        region.center = lastLocation.coordinate
                    }
                }

                VStack {
                    Spacer()
                    TripStatsCard(trip: trip)
                        .padding()
                }
            } else {
                Map(coordinateRegion: $region, showsUserLocation: true)
                    .ignoresSafeArea()
            }
        }
    }
}

struct TripStatsCard: View {
    let trip: Trip

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Distance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDistance(trip.distance))
                        .font(.title2)
                        .bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDuration(Date().timeIntervalSince(trip.startDate)))
                        .font(.title2)
                        .bold()
                }
            }
            HStack {
                VStack(alignment: .leading) {
                    Text("Points")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(trip.locations.count)")
                        .font(.title3)
                }
                Spacer()
                if let lastLocation = trip.locations.last {
                    VStack(alignment: .trailing) {
                        Text("Speed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(formatSpeed(lastLocation.speed))
                            .font(.title3)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 5)
    }

    private func formatDistance(_ distance: Double) -> String {
        let km = distance / 1000
        return String(format: "%.2f km", km)
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        return String(format: "%02d:%02d", hours, minutes)
    }

    private func formatSpeed(_ speed: Double) -> String {
        let kmh = speed * 3.6
        return String(format: "%.1f km/h", kmh)
    }
}
