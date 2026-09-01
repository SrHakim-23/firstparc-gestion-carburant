# FirstParc Frontend

A modern Flutter web application for managing fleet operations, purchases, invoicing, repairs, treasury, and more. This is the frontend part of the FirstParc system, built with Flutter for cross-platform compatibility.

## 📋 Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the Application](#running-the-application)
- [Project Structure](#project-structure)
- [Dependencies](#dependencies)
- [Building for Production](#building-for-production)
- [Development Guidelines](#development-guidelines)

## ✨ Features

### Core Modules

- **Dashboard**: Overview with charts, statistics, and quick access to key metrics
- **Authentication**: Login and signup with JWT token-based authentication
- **Achats (Purchases)**: 
  - Structure management (Articles, Categories, Families, Suppliers, Clients, Sub-clients)
  - Order history and new orders
  - Activity by subsidiary
  - Location by depot
- **Facturation (Invoicing)**: Invoice creation, history, and management
- **Reparations (Repairs)**: Repair requests, tracking, and category management
- **Tresorerie (Treasury)**: Cash flow, payments, bank accounts management
- **Gestion Budgetaire (Budget Management)**: Budget planning and tracking
- **Utilisateurs (Users)**: User management, roles, and permissions
- **Configuration**: System settings, notifications, and company information

### Key Capabilities

- 📊 Interactive charts and data visualization using `fl_chart`
- 📱 Responsive design supporting mobile, tablet, and desktop views
- 🔐 Secure authentication with JWT tokens
- 🌐 Multi-platform support (Web, Android, iOS, Windows, macOS, Linux)
- 🎨 Modern UI with Google Fonts and custom theming
- 📁 File and image picker support
- 🔍 Advanced filtering and search capabilities
- 📅 Date formatting and internationalization support

## 📦 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (version 3.7.0 or higher)
  - Check your Flutter version: `flutter --version`
  - Install from [flutter.dev](https://flutter.dev/docs/get-started/install)
- **Dart SDK** (comes with Flutter)
- **Backend API** running (see [FirstParc Backend README](../FirstParc%20Backend/README.md))
  - Default API URL: `http://localhost:5001/api/`
- **IDE** (recommended: VS Code or Android Studio with Flutter plugins)

## 🚀 Installation

1. **Clone the repository** (if not already done):
   ```bash
   git clone <repository-url>
   cd FirstParc/FirstParc\ Frontend
   ```

2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify Flutter setup**:
   ```bash
   flutter doctor
   ```
   Ensure all required components are installed and configured.

## ⚙️ Configuration

### API Configuration

The API base URL is configured in `lib/src/core/constants/constants.dart`:

```dart
const UrlApi = "http://localhost:5001/api/";
```

**For production**, update this URL to point to your production API server.

### Environment Setup

1. **Development**: Uses `http://localhost:5001/api/` by default
2. **Production**: Update the `UrlApi` constant in `constants.dart` before building

### Launcher Icons

The app uses custom launcher icons configured in `pubspec.yaml`. To regenerate icons:

```bash
flutter pub run flutter_launcher_icons
```

## 🏃 Running the Application

### Development Mode

1. **Start the backend API** (see backend README for instructions)

2. **Run the Flutter app**:
   ```bash
   flutter run -d chrome
   ```
   Or specify a different device:
   ```bash
   flutter run -d windows    # Windows desktop
   flutter run -d macos      # macOS desktop
   flutter run -d linux      # Linux desktop
   flutter run -d android    # Android device/emulator
   flutter run -d ios        # iOS device/simulator
   ```

3. **Hot Reload**: Press `r` in the terminal while the app is running
4. **Hot Restart**: Press `R` in the terminal
5. **Quit**: Press `q` in the terminal

### Web Development

For web development with hot reload:

```bash
flutter run -d chrome --web-port=8080
```

The app will be available at `http://localhost:8080`

## 📁 Project Structure

```
lib/
├── main.dart                 # Application entry point
└── src/
    ├── app/                  # App configuration and routing
    │   ├── app.dart         # Main app widget
    │   └── router.dart      # Route definitions
    │
    ├── core/                 # Core functionality
    │   ├── constants/       # App constants and configuration
    │   ├── services/        # API service classes
    │   ├── theme/           # App theming
    │   └── utils/           # Utility functions (responsive, etc.)
    │
    ├── features/             # Feature modules
    │   ├── auth/            # Authentication (login, signup)
    │   └── dashboard/       # Dashboard and main screens
    │       └── presentation/
    │           ├── screens/           # Main dashboard screens
    │           ├── screens_dash/      # Detailed feature screens
    │           │   ├── Achats/       # Purchase management
    │           │   ├── Fichier/      # File/configuration screens
    │           │   └── utilisateurs/ # User management
    │           └── shell/            # Layout components (sidebar, header)
    │
    └── shared/               # Shared components
        └── widgets/         # Reusable widgets
```

## 📚 Dependencies

### Main Dependencies

- **flutter**: Core Flutter framework
- **cupertino_icons**: iOS-style icons
- **google_fonts**: Google Fonts integration
- **fl_chart**: Beautiful charts and graphs
- **animated_background**: Animated background effects
- **shared_preferences**: Local storage for settings and tokens
- **intl**: Internationalization and date formatting
- **file_picker**: File selection functionality
- **image_picker**: Image selection from gallery/camera
- **tabbed_view**: Tabbed interface components
- **flutter_dynamic_filter**: Dynamic filtering capabilities
- **http**: HTTP client for API calls

### Dev Dependencies

- **flutter_test**: Testing framework
- **flutter_launcher_icons**: Generate app launcher icons
- **flutter_lints**: Linting rules for code quality

See `pubspec.yaml` for complete dependency list and versions.

## 🏗️ Building for Production

### Web Build

```bash
flutter build web
```

Output will be in `build/web/`. Deploy this directory to your web server.

### Android Build

```bash
flutter build apk --release        # APK file
flutter build appbundle --release  # App Bundle for Play Store
```

### iOS Build

```bash
flutter build ios --release
```

### Desktop Builds

```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

## 💻 Development Guidelines

### Code Style

- Follow Flutter/Dart style guidelines
- Use `flutter_lints` rules (configured in `analysis_options.yaml`)
- Run `flutter analyze` before committing

### Responsive Design

The app uses responsive design patterns:
- Mobile views: `<feature>_mobile_view.dart`
- Tablet views: `<feature>_tablet_view.dart`
- Desktop views: `<feature>_desktop_view.dart`

See `lib/src/core/utils/responsive.dart` for responsive utilities.

### API Services

API services are located in `lib/src/core/services/`. Each service handles:
- HTTP requests to specific endpoints
- Error handling
- Response parsing

Example service structure:
```dart
class ExampleApiService {
  static Future<List<Model>> getItems() async {
    // API call implementation
  }
}
```

### State Management

The app uses Flutter's built-in state management. Consider using:
- `StatefulWidget` for local state
- Provider or Riverpod for global state (if needed)

### Theming

App theme is defined in `lib/src/core/theme/app_theme.dart`. Colors are defined in `lib/src/core/constants/constants.dart`.

## 🔧 Troubleshooting

### Common Issues

1. **API Connection Errors**
   - Ensure the backend API is running on `http://localhost:5001`
   - Check CORS settings in the backend
   - Verify the `UrlApi` constant in `constants.dart`

2. **Dependencies Issues**
   ```bash
   flutter clean
   flutter pub get
   ```

3. **Build Errors**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

4. **Web Build Issues**
   - Ensure Chrome is installed for web development
   - Try `flutter run -d chrome --web-renderer html` if CanvasKit has issues

## 📝 Notes

- The app uses JWT authentication. Tokens are stored in `SharedPreferences`
- Date formats use `intl` package with format: `yyyy/MM/dd`
- Default date range: Last year to today
- The app supports multiple languages through the `intl` package

## 🤝 Contributing

1. Follow the existing code structure
2. Maintain responsive design for all new screens
3. Add appropriate error handling
4. Update this README if adding new features or dependencies

## 📄 License

[Add your license information here]

## 🔗 Related Documentation

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Backend API Documentation](../FirstParc%20Backend/README.md)

---

**Version**: 1.0.0+1  
**Flutter SDK**: ^3.7.0  
**Last Updated**: 2024
