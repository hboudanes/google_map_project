# Maps Navigator - Flutter Google Maps App

A comprehensive Flutter application that demonstrates Google Maps integration with real-time location services, route planning, and interactive navigation features.

## 🚀 Features

### Core Functionality
- **Real-time Location Tracking**: Get current user location with high accuracy
- **Interactive Google Maps**: Full-featured map with zoom, pan, and custom markers
- **Route Planning**: Calculate and display driving directions between locations
- **Turn-by-Turn Navigation**: Detailed step-by-step directions with distance and duration
- **Location Discovery**: Find closest and farthest locations from current position
- **Custom Destinations**: Long-press on map to set custom destination points

### User Interface
- **Modern Material Design**: Clean and intuitive user interface
- **Responsive Layout**: Optimized for different screen sizes
- **Interactive Markers**: Tap markers to get route information
- **Bottom Sheet Navigation**: Detailed directions in an elegant bottom sheet
- **Loading States**: Visual feedback during location and route requests
- **Error Handling**: Comprehensive error messages and user guidance

### Technical Features
- **State Management**: GetX for reactive state management
- **API Integration**: Google Routes API for accurate directions
- **Permission Handling**: Automatic location permission requests
- **Polyline Rendering**: Real-time route visualization on map
- **Distance Calculations**: Precise distance measurements between points

## 📱 Screenshots

The app provides a clean, modern interface with:
- Blue-themed navigation bar with action buttons
- Interactive map with multiple location markers
- Floating action button for quick route access
- Detailed directions in a slide-up bottom sheet

## 🛠️ Technical Stack

### Dependencies
- **Flutter SDK**: ^3.9.0
- **google_maps_flutter**: ^2.5.0 - Google Maps integration
- **geolocator**: ^10.1.0 - Location services
- **permission_handler**: ^11.0.1 - Permission management
- **http**: ^1.5.0 - API communication
- **get**: ^4.6.6 - State management and navigation

### Architecture
The app follows a clean architecture pattern with:

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # App configuration
├── controllers/
│   └── map_controller.dart   # Main business logic
├── models/
│   ├── location_data.dart    # Location data model
│   ├── direction_step.dart   # Navigation step model
│   └── route_response.dart   # API response model
├── repositories/
│   └── location_repository.dart # Data layer
└── views/
    └── map_screen.dart       # UI layer
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Google Maps API Key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd google_map_test
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Google Maps API**
   - Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
   - Enable the following APIs:
     - Maps SDK for Android
     - Maps SDK for iOS
     - Routes API
   - Update the API key in `lib/repositories/location_repository.dart`:
     ```dart
     static const String googleApiKey = 'YOUR_API_KEY_HERE';
     ```

4. **Platform-specific setup**

   **Android** (`android/app/src/main/AndroidManifest.xml`):
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY_HERE"/>
   ```

   **iOS** (`ios/Runner/AppDelegate.swift`):
   ```swift
   GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 📖 Usage Guide

### Basic Navigation
1. **Launch the app** - It will automatically request location permission
2. **View your location** - Blue marker shows your current position
3. **Explore locations** - Red markers show predefined NYC landmarks
4. **Get directions** - Tap any marker or use the "Closest Route" button

### Advanced Features
1. **Custom destinations** - Long-press anywhere on the map to set a custom destination
2. **Route details** - View detailed turn-by-turn directions in the bottom sheet
3. **Clear routes** - Use the clear button in the app bar to remove all routes
4. **Location info** - App shows closest and farthest locations from your position

### Predefined Locations
The app includes 10 famous NYC locations:
- Central Park
- Times Square
- Statue of Liberty
- Brooklyn Bridge
- Empire State Building
- One World Trade Center
- High Line
- Yankee Stadium
- Coney Island
- Grand Central Terminal

## 🔧 API Integration

### Google Routes API
The app uses Google's Routes API v2 for:
- **Route calculation** with traffic awareness
- **Turn-by-turn directions** with detailed instructions
- **Distance and duration** calculations
- **Polyline encoding** for route visualization

### API Request Format
```dart
{
  "origin": {"location": {"latLng": {"latitude": 40.7589, "longitude": -73.9851}}},
  "destination": {"location": {"latLng": {"latitude": 40.7851, "longitude": -73.9683}}},
  "travelMode": "DRIVE",
  "routingPreference": "TRAFFIC_AWARE",
  "languageCode": "en-US",
  "units": "METRIC"
}
```

## 🏗️ Code Structure

### MapController
The main controller handles:
- Location permission requests
- Current location tracking
- Route calculation and display
- Marker management
- UI state management

### LocationRepository
Data layer responsible for:
- Google Routes API communication
- Location data processing
- Polyline decoding
- Distance calculations

### Models
- **LocationData**: Represents a location with name, position, and description
- **DirectionStep**: Individual navigation instruction with distance and duration
- **RouteResponse**: Complete route information including polyline and steps

## 🎨 UI Components

### MapScreen
- Google Maps widget with custom configuration
- App bar with location and clear buttons
- Floating action button for quick navigation
- Loading states and error handling

### Bottom Sheet
- Route information display
- Step-by-step directions
- Distance and duration summary
- Interactive list of navigation steps

## 🔒 Permissions

The app requires the following permissions:
- **Location**: For current position tracking
- **Internet**: For API communication
- **Network State**: For connectivity checks

## 🐛 Troubleshooting

### Common Issues

1. **Maps not loading**
   - Verify API key is correctly configured
   - Check that Maps SDK is enabled in Google Cloud Console
   - Ensure proper platform-specific setup

2. **Location not found**
   - Grant location permission when prompted
   - Enable location services on device
   - Check GPS/network location settings

3. **Routes not displaying**
   - Verify Routes API is enabled
   - Check API key has proper permissions
   - Ensure internet connectivity

4. **Polyline not updating**
   - The app includes a fix for real-time polyline updates
   - Uses `Get.forceAppUpdate()` to refresh the UI

## 🚀 Future Enhancements

Potential improvements for the app:
- **Offline maps** support
- **Multiple route options** comparison
- **Traffic information** display
- **Voice navigation** integration
- **Route sharing** functionality
- **Favorites** and saved locations
- **Search** functionality for locations
- **Dark mode** theme support

## 📄 License

This project is for educational and demonstration purposes. Please ensure you have proper Google Maps API licensing for production use.

## 🤝 Contributing

Feel free to contribute to this project by:
- Reporting bugs
- Suggesting new features
- Submitting pull requests
- Improving documentation

## 📞 Support

For issues and questions:
- Check the troubleshooting section
- Review Google Maps API documentation
- Ensure all dependencies are up to date
- Verify API key configuration

---

**Note**: This app requires a valid Google Maps API key and proper platform configuration to function correctly. Make sure to follow all setup instructions carefully.