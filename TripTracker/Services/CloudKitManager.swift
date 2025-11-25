import Foundation
import CloudKit

class CloudKitManager {
    private let container: CKContainer
    private let privateDatabase: CKDatabase

    init() {
        container = CKContainer.default()
        privateDatabase = container.privateCloudDatabase
    }

    func syncTrip(_ trip: Trip) {
        let record: CKRecord
        if let recordID = trip.recordID {
            record = CKRecord(recordType: "Trip", recordID: recordID)
        } else {
            record = CKRecord(recordType: "Trip")
        }

        record["name"] = trip.name as CKRecordValue
        record["startDate"] = trip.startDate as CKRecordValue
        if let endDate = trip.endDate {
            record["endDate"] = endDate as CKRecordValue
        }
        record["isActive"] = trip.isActive as CKRecordValue

        if let locationsData = try? JSONEncoder().encode(trip.locations) {
            record["locations"] = String(data: locationsData, encoding: .utf8) as CKRecordValue?
        }

        privateDatabase.save(record) { savedRecord, error in
            if let error = error {
                print("CloudKit save error: \(error.localizedDescription)")
            } else {
                print("Trip synced to CloudKit successfully")
            }
        }
    }

    func fetchTrips(completion: @escaping ([Trip]) -> Void) {
        let query = CKQuery(recordType: "Trip", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "startDate", ascending: false)]

        privateDatabase.perform(query, inZoneWith: nil) { records, error in
            if let error = error {
                print("CloudKit fetch error: \(error.localizedDescription)")
                completion([])
                return
            }

            let trips = records?.compactMap { record -> Trip? in
                guard let name = record["name"] as? String,
                      let startDate = record["startDate"] as? Date else { return nil }

                let endDate = record["endDate"] as? Date
                let isActive = record["isActive"] as? Bool ?? false

                var locations: [TripLocation] = []
                if let locationsString = record["locations"] as? String,
                   let locationsData = locationsString.data(using: .utf8),
                   let decodedLocations = try? JSONDecoder().decode([TripLocation].self, from: locationsData) {
                    locations = decodedLocations
                }

                var trip = Trip(name: name, startDate: startDate, endDate: endDate, locations: locations, isActive: isActive)
                trip.recordID = record.recordID
                return trip
            } ?? []

            DispatchQueue.main.async {
                completion(trips)
            }
        }
    }

    func deleteTrip(_ trip: Trip) {
        guard let recordID = trip.recordID else { return }

        privateDatabase.delete(withRecordID: recordID) { _, error in
            if let error = error {
                print("CloudKit delete error: \(error.localizedDescription)")
            } else {
                print("Trip deleted from CloudKit")
            }
        }
    }
}
