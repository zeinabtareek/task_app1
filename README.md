# Crypto Dashboard - Flutter Application

A professional SaaS-style crypto dashboard application built with Flutter, featuring Supabase authentication, CoinRanking API integration, and a modern wallet-style UI design.

## ✨ Features

### Authentication
- ✅ User registration and login using Supabase
- ✅ Secure session management with automatic state persistence
- ✅ Logout functionality with confirmation dialog
- ✅ Logout icon visible on all main screens (Home/Favorites)

### Main Navigation
- ✅ Tab-based navigation between Home and Favorites
- ✅ Persistent bottom navigation bar
- ✅ Smooth transitions and animations

### Home Screen
- ✅ Modern wallet-style UI design
- ✅ Profile avatar and notification icons
- ✅ Paginated list of all cryptocurrencies with infinite scroll
- ✅ Favorite toggle button for each cryptocurrency
- ✅ Sort functionality (by price, market cap, 24h volume, change, listing date)
- ✅ Pull-to-refresh functionality
- ✅ Clean, minimalist design with optimized typography

### Favorites Screen
- ✅ List of favorited cryptocurrencies
- ✅ Real-time updates when favorites change
- ✅ Empty state handling with helpful messages

### Detail View (Modal Bottom Sheet)
- ✅ iOS-style draggable modal bottom sheet
- ✅ Large, prominent price display
- ✅ Percentage change indicator with color coding
- ✅ Interactive price history chart (Line Chart with sparkline data)
- ✅ Statistics section (Rank, Market Cap, Trading Volume)
- ✅ Circular coin icons with proper error handling
- ✅ Favorite toggle in detail view
- ✅ Additional information (description, website links)

### Technical Implementation
- ✅ Clean Architecture pattern (Data, Domain, Presentation layers)
- ✅ Riverpod for reactive state management
- ✅ Hive for local data persistence (favorites)
- ✅ Comprehensive error handling with user-friendly notifications
- ✅ Modern dark theme with custom color scheme
- ✅ Optimized image loading with caching
- ✅ Network error handling and retry mechanisms

## 📁 Project Structure

```
lib/
├── core/
│   ├── config/
│   │   └── env.dart                    # Environment configuration
│   ├── constants/
│   │   └── app_constants.dart          # App-wide constants
│   ├── errors/
│   │   └── failures.dart               # Error types
│   ├── services/
│   │   └── favorites_service.dart      # Favorites service (Hive wrapper)
│   └── utils/
│       └── error_handler.dart          # Error handling utilities
├── data/
│   ├── datasources/
│   │   ├── local/
│   │   │   └── favorites_local_datasource.dart
│   │   └── remote/
│   │       ├── api_calls.dart          # All API endpoint implementations
│   │       └── coinranking_api.dart    # CoinRanking API wrapper
│   ├── models/
│   │   ├── crypto_currency_model.dart
│   │   └── crypto_detail_model.dart
│   └── repositories/
│       ├── auth_repository_impl.dart
│       ├── crypto_repository_impl.dart
│       └── favorites_repository_impl.dart
├── domain/
│   └── entities/
│       ├── crypto_currency.dart
│       └── crypto_detail.dart
└── presentation/
    ├── providers/
    │   ├── auth_provider.dart          # Authentication state
    │   ├── crypto_provider.dart        # Cryptocurrency data state
    │   └── favorites_provider.dart     # Favorites state
    ├── screens/
    │   ├── auth/
    │   │   ├── login_screen.dart
    │   │   └── register_screen.dart
    │   ├── detail/
    │   │   └── crypto_detail_modal.dart
    │   ├── favorites/
    │   │   └── favorites_screen.dart
    │   ├── home/
    │   │   └── home_screen.dart
    │   └── splash/
    │       └── splash_screen.dart
    └── widgets/
        ├── crypto_item.dart            # Cryptocurrency list item
        └── sort_bottom_sheet.dart      # Sort options modal
```

## 🚀 Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd task_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Environment Configuration**
   The API keys are already configured in `lib/core/config/env.dart`:
   - Supabase URL and anon key
   - CoinRanking API key
   - Google OAuth client IDs

4. **Run the application**
   ```bash
   flutter run
   ```

## 📦 Dependencies

### Core Dependencies
- `flutter_riverpod: ^2.6.1` - State management
- `supabase_flutter: ^2.7.1` - Authentication
- `hive: ^2.2.3` & `hive_flutter: ^1.1.0` - Local database
- `dio: ^5.7.0` - HTTP client
- `fl_chart: ^0.69.0` - Chart visualization
- `cached_network_image: ^3.4.1` - Image caching
- `equatable: ^2.0.5` - Value equality
- `intl: ^0.19.0` - Internationalization

### Dev Dependencies
- `flutter_lints: ^5.0.0` - Code quality

## 🏗️ Architecture

The application follows **Clean Architecture** principles:

- **Presentation Layer**: UI components, state management (Riverpod), and user interactions
- **Domain Layer**: Business entities and interfaces
- **Data Layer**: API clients, local storage, and repository implementations

### API Endpoints

All API endpoints are centralized in `lib/data/datasources/remote/api_calls.dart`:

- `getCoins()` - Get list of cryptocurrencies with pagination and sorting
- `getCoinDetail()` - Get detailed information about a specific cryptocurrency
- `getCoinHistory()` - Get price history for chart visualization
- `getCoinPrice()` - Get coin price at a specific timestamp
- `getCoinStats()` - Get stats for a selection of coins
- `getCoinPriceHistory()` - Get coin price history
- `getTags()` - Get list of tags (categories/ecosystems)
- `getTagDetails()` - Get tag details

## 🔄 State Management

The app uses **Riverpod** for state management:

- `authStateNotifierProvider`: Handles authentication state with reactive updates
- `cryptoListProvider`: Manages cryptocurrency list with pagination and sorting
- `cryptoDetailProvider`: Fetches individual cryptocurrency details
- `favoritesProvider`: Manages user's favorite cryptocurrencies with local persistence

## 💾 Data Persistence

Favorites are stored locally using **Hive**:
- Favorites persist across app restarts
- No network required for favorites functionality
- Fast and efficient local storage
- Automatic synchronization with UI state

## 🌐 API Integration

### CoinRanking API
Used for fetching cryptocurrency data:
- Paginated coin listings with sorting
- Individual coin details
- Price history data (sparkline)
- Coin statistics
- Tags and categories

### Supabase
Used for authentication:
- User registration
- User login
- Session management
- Secure token storage

## 🎨 UI/UX Design

- **Dark Theme**: Custom dark color scheme with purple-grey backgrounds
- **Wallet-Style Design**: Modern, clean interface inspired by crypto wallet apps
- **Typography**: Optimized font sizes with letter spacing for better readability
- **Circular Icons**: Clean circular coin icons with proper error handling
- **Smooth Animations**: Smooth transitions and scroll animations
- **Responsive Layout**: Works on various screen sizes

## 🧪 Testing

The project structure supports easy testing:
- Unit tests for repositories and services
- Widget tests for UI components
- Integration tests for user flows

## 📝 Code Quality

- Clean, readable code without excessive comments
- Separation of concerns following Clean Architecture
- Comprehensive error handling
- Type-safe code with Dart's strong typing
- Linting with flutter_lints

## 🔮 Future Enhancements

- [ ] Add unit tests
- [ ] Implement search functionality
- [ ] Add more chart types (Candlestick)
- [ ] Add price alerts
- [ ] Implement portfolio tracking
- [ ] Add more time periods for charts
- [ ] Improve offline support
- [ ] Add transaction history
- [ ] Implement price comparison

## 📄 License

This project is developed as part of a coding challenge for Marsky Team.

---

**Note**: This application requires an active internet connection to fetch cryptocurrency data. Favorites are stored locally and work offline.

## 👨‍💻 Developer

Developed with ❤️ using Flutter and Clean Architecture principles.
