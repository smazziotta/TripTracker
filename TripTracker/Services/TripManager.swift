import Foundation
import CoreLocation
import Combine

class TripManager: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var currentTrip: Trip?

    private let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        loadTrips()
        setupLocationTracking()
    }

    private func setupLocationTracking() {
        locationManager.locationUpdateHandler = { [weak self] location in
            self?.addLocationToCurrentTrip(location)
        }
    }

    func startNewTrip(name: String) {
        let trip = Trip(name: name, startDate: Date(), isActive: true)
        currentTrip = trip
        trips.insert(trip, at: 0)
        locationManager.startTracking()
        saveTrips()
    }

    func endCurrentTrip() {
        guard var trip = currentTrip, let index = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        trip.endDate = Date()
        trip.isActive = false
        trips[index] = trip
        currentTrip = nil
        locationManager.stopTracking()
        saveTrips()
    }

    private func addLocationToCurrentTrip(_ location: CLLocation) {
        guard var trip = currentTrip,
              let index = trips.firstIndex(where: { $0.id == trip.id }),
              location.horizontalAccuracy >= 0 && location.horizontalAccuracy <= 50 else { return }

        let tripLocation = TripLocation(from: location)
        trip.locations.append(tripLocation)
        trips[index] = trip
        currentTrip = trip
        saveTrips()
    }

    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
        if currentTrip?.id == trip.id {
            currentTrip = nil
            locationManager.stopTracking()
        }
        saveTrips()
    }

    private func saveTrips() {
        guard let data = try? JSONEncoder().encode(trips) else { return }
        UserDefaults.standard.set(data, forKey: "savedTrips")
    }

    private func loadTrips() {
        guard let data = UserDefaults.standard.data(forKey: "savedTrips"),
              let savedTrips = try? JSONDecoder().decode([Trip].self, from: data) else { return }
        trips = savedTrips
        currentTrip = trips.first { $0.isActive }
        if currentTrip != nil {
            locationManager.startTracking()
        }
    }

    func requestLocationPermission() {
        locationManager.requestPermission()
    }
}
