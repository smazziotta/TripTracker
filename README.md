# TripTracker iOS App

A native iOS application built with SwiftUI for tracking personal trips with real-time GPS location tracking and cloud synchronization.

## Features

- **Real-time GPS Tracking**: Track your location in real-time while traveling
- **Map Visualization**: View your trips on an interactive map with routes and location points
- **Cloud Sync**: Automatic synchronization across devices using iCloud/CloudKit
- **Trip Management**: Start, stop, and view detailed statistics for each trip
- **Background Tracking**: Continue tracking even when the app is in the background

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+
- Active Apple Developer account (for CloudKit and location services)

## Project Structure

```
TripTracker/
├── TripTrackerApp.swift          # App entry point
├── Models/
│   └── Trip.swift                # Data models for Trip and TripLocation
├── Services/
│   ├── LocationManager.swift     # GPS location tracking service
│   ├── TripManager.swift         # Trip management and coordination
│   └── CloudKitManager.swift     # iCloud sync functionality
├── Views/
│   ├── ContentView.swift         # Main view with tabs
│   └── MapView.swift             # Map visualization components
├── Info.plist                    # App configuration and permissions
├── TripTracker.entitlements      # CloudKit capabilities
└── Assets.xcassets/              # App icons and assets
```

## Setup Instructions

### 1. Open in Xcode

```bash
open TripTracker.xcodeproj
```

### 2. Configure Signing & Capabilities

1. Select the TripTracker project in Xcode
2. Select the TripTracker target
3. Go to "Signing & Capabilities" tab
4. Select your team from the dropdown
5. Xcode will automatically generate a bundle identifier

### 3. Enable CloudKit

1. In "Signing & Capabilities", click "+ Capability"
2. Add "iCloud"
3. Check "CloudKit"
4. Xcode will create a default container

### 4. Configure Location Permissions

The app requires location permissions which are already configured in Info.plist:
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`
- Background location updates capability

### 5. Build and Run

1. Select a physical iOS device or simulator (iOS 16.0+)
2. Click the Run button (⌘R)
3. Grant location permissions when prompted

## Usage

### Starting a Trip

1. Open the app and tap the "+" button in the Trips tab
2. Enter a name for your trip
3. Tap "Start Tracking"
4. The app will begin recording your GPS location

### Viewing Active Trip

1. Switch to the "Track" tab to see real-time tracking
2. View live statistics: distance, duration, speed, and data points
3. Your route is displayed on the map in real-time

### Ending a Trip

1. Go to the Trips tab
2. Swipe left on the active trip
3. Tap "End" to stop tracking

### Viewing Past Trips

1. Navigate to the Trips tab
2. Tap on any completed trip to view details
3. See the full route on the map with statistics

## Key Features Explained

### Location Tracking

- Uses Core Location framework for GPS data
- Filters locations with accuracy better than 50 meters
- Records location every 10 meters or significant change
- Continues tracking in background mode

### Data Storage

- Local persistence using UserDefaults with JSON encoding
- Automatic cloud sync via CloudKit
- Trips stored with all location points, timestamps, and metadata

### Map Visualization

- Interactive maps using MapKit
- Route visualization with polylines
- Location markers for trip points
- Auto-zooming to fit trip bounds

### Cloud Sync

- Automatic sync to iCloud when trips are created or ended
- Syncs across all devices signed into the same iCloud account
- Trip deletion synced across devices

## Customization

### Change Distance Filter

In `LocationManager.swift:19`, modify:
```swift
locationManager.distanceFilter = 10 // Change to desired meters
```

### Change Location Accuracy

In `LocationManager.swift:18`, modify:
```swift
locationManager.desiredAccuracy = kCLLocationAccuracyBest
// Options: kCLLocationAccuracyBest, kCLLocationAccuracyNearestTenMeters, etc.
```

### Modify Accuracy Threshold

In `TripManager.swift:43`, change the accuracy filter:
```swift
location.horizontalAccuracy <= 50 // Change threshold in meters
```

## Troubleshooting

### Location Not Updating

- Ensure location permissions are granted (Always)
- Check device location services are enabled
- Verify you're testing on a physical device (simulator has limited GPS)

### CloudKit Not Syncing

- Verify you're signed into iCloud on the device
- Check CloudKit capability is enabled in Xcode
- Ensure network connectivity

### App Crashes on Launch

- Clean build folder (⌘⇧K)
- Delete derived data
- Rebuild the project

## Future Enhancements

Potential features to add:
- Export trips to GPX format
- Trip statistics and analytics
- Photo attachments to locations
- Social sharing capabilities
- Offline map tiles
- Battery optimization modes

## License

This project is provided as-is for educational and personal use.

## Privacy

This app:
- Tracks location only when explicitly started by user
- Stores data locally and in your private iCloud account
- Does not share data with third parties
- Does not collect analytics or telemetry
