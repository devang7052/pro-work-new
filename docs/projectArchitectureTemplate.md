# Flutter Project Architecture Template

## Project Structure Overview

```
lib/
├── features/
│   └── [feature_name]/
│       ├── screens/
│       │   └── [screen_name]_screen.dart
│       ├── controller/
│       │   └── [feature_name]_controller.dart
│       └── widgets/
│           └── [widget_name]_widget.dart
├── models/
│   └── [model_name]_model.dart
├── repositories/
│   └── [feature_name]/
│       ├── [feature_name]_repository.dart (abstract)
│       ├── [feature_name]_repository_impl.dart (implementation)
│       └── [feature_name]_repository_mock.dart (mock)
├── utils/
│   ├── theme/
│   ├── constants/
│   ├── helpers/
│   └── formatters/
├── controllers/
│   └── [feature_name]/
│       ├── [feature_name]_state.dart
│       └── [feature_name]_controller.dart
└── main.dart
```

## Architecture Guidelines

### 1. Features Folder Structure
```
features/
└── [feature_name]/
    ├── screens/           # UI only, no business logic
    ├── controller/        # Business logic for screens
    └── widgets/          # Reusable UI components
```

**Rules:**
- Each feature should be independent and self-contained
- Screens contain only UI code and widget composition
- Controllers handle all business logic and state management calls
- Widgets are reusable UI components specific to the feature

### 2. Models Folder
```
models/
├── [entity_name]_model.dart
├── api_response_model.dart
└── error_model.dart
```

**Rules:**
- Define data structures that match backend API responses
- Include serialization methods (fromJson, toJson)
- Use proper data types and nullable fields
- Include validation methods if needed

### 3. Repository Pattern
```
repositories/
└── [feature_name]/
    ├── [feature_name]_repository.dart      # Abstract interface
    ├── [feature_name]_repository_impl.dart # Real API implementation
    └── [feature_name]_repository_mock.dart # Mock data implementation
```

**Rules:**
- Abstract repository defines the contract/interface
- Implementation repository handles real API calls
- Mock repository provides fake data for development
- Use dependency injection to switch between mock and real data
- make all the ui such that they adaptive for all screen sizes use screen util

### 4. Utils Folder Organization
```
utils/
├── theme/
│   ├── app_theme.dart
│   ├── colors.dart
│   └── text_styles.dart
├── constants/
│   ├── app_constants.dart
│   ├── api_constants.dart
│   └── string_constants.dart
├── helpers/
│   ├── date_helper.dart
│   ├── validation_helper.dart
│   └── network_helper.dart
└── formatters/
    ├── currency_formatter.dart
    └── date_formatter.dart
```

### 5. Stream-based Controller Pattern Structure
This pattern is used for state management. It leverages Dart's `Stream` API to manage and expose application state changes reactively.

```
controllers/
└── [feature_name]/
    ├── [feature_name]_state.dart     # Defines the state object for the feature
    └── [feature_name]_controller.dart # Contains business logic and manages state stream
```

**Rules:**
- **State Definition**: A dedicated `[feature_name]_state.dart` file defines the immutable state object for the feature. This object should represent all necessary UI data.
- **Controller**: The `[feature_name]_controller.dart` manages the state. It exposes a `Stream` of its state, allowing UI components to reactively update when the state changes.
- **Immutability**: State objects should be immutable. Use `copyWith` methods to create new state instances when changes occur.
- **StreamController**: Controllers use `StreamController` to add new state objects to the stream.
- **UI Updates**: `StreamBuilder` widgets in the UI listen to the controller's state stream to rebuild when new states are emitted.

## Naming Conventions

### Files and Folders
- **Folders**: Use snake_case (e.g., `user_profile`, `order_history`)
- **Dart files**: Use snake_case with descriptive suffixes
  - Screens: `[feature]_screen.dart`
  - Controllers: `[feature]_controller.dart`
  - Models: `[entity]_model.dart`
  - Repositories: `[feature]_repository.dart`
  - States: `[feature]_state.dart` # New convention for state files
  
### Classes and Variables
- **Classes**: Use PascalCase (e.g., `UserProfileScreen`, `OrderHistoryController`, `HomeState`)
- **Variables/Methods**: Use camelCase (e.g., `userName`, `fetchUserData()`)
- **Constants**: Use SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)

## Implementation Rules

### Screen Implementation
- Screens should be StatelessWidget when possible
- Use StreamBuilder for state management, listening to the feature's controller stream.
- Keep UI code clean and readable
- Delegate all logic to controllers

### Controller Implementation
- Controllers should not contain UI code
- Handle form validation, data transformation
- Coordinate with repositories for data fetching
- Manage and emit new state objects through a StreamController

### Repository Implementation
- Abstract repository defines all required methods
- Implementation repository uses HTTP clients for API calls
- Mock repository returns static/fake data
- Handle errors consistently across all implementations

## Mock Data Strategy

### For Development Phase
1. Create mock repositories that return realistic fake data
2. Use Future.delayed() to simulate network delays
3. Include various scenarios (success, error, empty states)
4. Structure mock data to match expected API responses

### Switching Between Mock and Real Data
```dart
// Use environment variables or build configurations
bool get useMockData => const bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);

// In dependency injection
if (useMockData) {
  getIt.registerLazySingleton<UserRepository>(() => UserRepositoryMock());
} else {
  getIt.registerLazySingleton<UserRepository>(() => UserRepositoryImpl());
}
```

## Key Dependencies to Include

```yaml
dependencies:
  # No specific state management packages like flutter_bloc needed with custom Stream-based controllers
  dio: ^5.3.2
  get_it: ^7.6.4
  json_annotation: ^4.8.1
  
dev_dependencies:
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
  flutter_lints: ^2.0.0
```

## Best Practices

1. **Separation of Concerns**: Keep UI, business logic, and data layers separate
2. **Dependency Injection**: Use GetIt or similar for dependency management
3. **Error Handling**: Implement consistent error handling across all layers
4. **Testing**: Structure code to be easily testable
5. **Documentation**: Add clear comments for complex business logic
6. **Code Reusability**: Create reusable widgets and utilities
7. **State Management**: Use the Stream-based Controller pattern consistently across features
8. **Mock Data**: Maintain realistic mock data that matches API contracts

## Template Usage Instructions

1. Replace `[feature_name]` with actual feature names (e.g., authentication, dashboard)
2. Replace `[screen_name]` with actual screen names (e.g., login, profile_edit)
3. Replace `[model_name]` with actual model names (e.g., user, product)
4. Follow the established patterns for new features
5. Maintain consistency in naming and structure across all features
6. Update mock repositories as API contracts are finalized