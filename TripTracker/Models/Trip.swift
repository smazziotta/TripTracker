import Foundation
import CoreLocation

struct Trip: Identifiable, Codable {
    var id: UUID
    var name: String
    var startDate: Date
    var endDate: Date?
    var locations: [TripLocation]
    var isActive: Bool

    var duration: TimeInterval? {
        guard let endDate = endDate else { return nil }
        return endDate.timeIntervalSince(startDate)
    }

    var distance: Double {
        guard locations.count > 1 else { return 0 }

        var totalDistance: Double = 0
        for i in 0..<(locations.count - 1) {
            let start = CLLocation(latitude: locations[i].latitude, longitude: locations[i].longitude)
            let end = CLLocation(latitude: locations[i + 1].latitude, longitude: locations[i + 1].longitude)
            totalDistance += start.distance(from: end)
        }
        return totalDistance
    }

    init(id: UUID = UUID(), name: String, startDate: Date = Date(), endDate: Date? = nil, locations: [TripLocation] = [], isActive: Bool = false) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.locations = locations
        self.isActive = isActive
    }
}

struct TripLocation: Identifiable, Codable {
    var id: UUID
    var latitude: Double
    var longitude: Double
    var altitude: Double
    var timestamp: Date
    var speed: Double
    var accuracy: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(id: UUID = UUID(), latitude: Double, longitude: Double, altitude: Double, timestamp: Date, speed: Double = 0, accuracy: Double = 0) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.timestamp = timestamp
        self.speed = speed
        self.accuracy = accuracy
    }

    init(from location: CLLocation) {
        self.id = UUID()
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.altitude = location.altitude
        self.timestamp = location.timestamp
        self.speed = location.speed
        self.accuracy = location.horizontalAccuracy
    }
}
