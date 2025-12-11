# Recipe Social - SwiftUI App

A fully functional social recipe sharing app built with SwiftUI that allows users to discover, share, and interact with recipes.

## Features

### Core Functionality
- **User Authentication**: Login/signup with username and email
- **Recipe Management**: Create, view, edit, and delete recipes
- **Social Features**: Like recipes and comments, add comments
- **Search & Discovery**: Advanced search with filters
- **Favorites**: Save and organize favorite recipes
- **User Profiles**: View and edit user profiles

### Technical Features
- **SwiftUI Architecture**: Modern declarative UI framework
- **MVVM Pattern**: Clean separation of concerns with ObservableObject
- **Offline Support**: Local data persistence with UserDefaults
- **Dark Mode**: System-wide theme support
- **Responsive Design**: Adaptive layouts for different screen sizes
- **Error Handling**: Graceful error states and user feedback
- **Loading States**: Smooth loading animations and indicators

### UI/UX Features
- **Polished Interface**: Clean, modern design with consistent styling
- **Smooth Animations**: Tasteful transitions and micro-interactions
- **Navigation**: Intuitive tab-based navigation
- **Empty States**: Helpful guidance when content is empty
- **Image Support**: AsyncImage for recipe photos with placeholders
- **Accessibility**: VoiceOver support and semantic labels

## Project Structure

```
RecipeApp/
├── RecipeAppApp.swift          # App entry point
├── Models/                     # Data models
│   ├── User.swift
│   ├── Recipe.swift
│   └── Comment.swift
├── ViewModels/                 # Business logic
│   └── AppState.swift
├── Views/                      # UI components
│   ├── ContentView.swift
│   ├── Authentication/
│   │   └── LoginView.swift
│   ├── Main/
│   │   └── MainTabView.swift
│   ├── Recipe/
│   │   ├── RecipeListView.swift
│   │   ├── RecipeDetailView.swift
│   │   └── AddRecipeView.swift
│   ├── Search/
│   │   └── SearchView.swift
│   ├── Favorites/
│   │   └── FavoritesView.swift
│   ├── Profile/
│   │   └── ProfileView.swift
│   └── Components/
│       ├── LoadingView.swift
│       └── EmptyStateView.swift
└── Assets.xcassets/           # App assets and icons
```

## Key Components

### Models
- **User**: User profile with authentication data
- **Recipe**: Complete recipe with ingredients, instructions, metadata
- **Comment**: User comments with likes and timestamps

### ViewModels
- **AppState**: Central state management with @Published properties
- Handles authentication, recipe CRUD, social interactions
- Implements offline caching and error handling

### Views
- **Authentication**: Login/signup flows with validation
- **Recipe Management**: Full CRUD operations with rich forms
- **Social Features**: Comments, likes, sharing functionality
- **Search**: Advanced filtering by category, difficulty, time
- **Profile**: User stats, recipe management, settings

## Getting Started

1. Open `RecipeApp.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

### Demo Account
- Username: `demo_user`
- Email: `demo@example.com`

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Architecture Highlights

### State Management
- Centralized app state with `@StateObject` and `@EnvironmentObject`
- Reactive UI updates with `@Published` properties
- Clean separation between UI and business logic

### Data Persistence
- Local storage using UserDefaults and Codable
- Automatic save/load on app lifecycle events
- Sample data generation for demo purposes

### Error Handling
- Comprehensive error states with user-friendly messages
- Loading indicators for async operations
- Graceful fallbacks for network/data issues

### Performance
- Lazy loading with LazyVGrid and List
- Efficient image loading with AsyncImage
- Minimal re-renders with proper state management

This app demonstrates modern iOS development best practices with SwiftUI, including clean architecture, responsive design, and polished user experience.