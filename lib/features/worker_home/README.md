# Worker Home Feature

This feature implements the worker home screen following the project architecture template.

## Architecture Components

### 1. State Management (`worker_home_state.dart`)
- **WorkerHomeState**: Immutable state class that manages:
  - Worker data (shop name, worker ID)
  - Recent bookings data
  - Loading states and errors

### 2. Business Logic (`worker_home_controller.dart`)
- **WorkerHomeController**: Handles:
  - Loading worker data from shared preferences or repository
  - Fetching worker bookings from API
  - State management using Streams

### 3. UI Layer (`worker_home_screen.dart`)
- **WorkerHomeScreen**: StatefulWidget that displays:
  - Welcome message with shop name
  - Top 5 recent bookings
  - Loading states and error handling

## Usage

```dart
// Navigate to worker home screen with userId
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => WorkerHomeScreen(userId: "your_user_id_here"),
  ),
);
```

## Key Features

### 1. Smart Data Loading
- First checks shared preferences for cached worker data
- If not found, fetches from repository and caches it
- Uses explicit userId for all operations

### 2. Shared Preferences Integration
- Stores worker data per user: `worker_shop_name_${userId}`
- Caches shop name and worker ID for faster subsequent loads
- Prevents unnecessary API calls

### 3. Booking Display
- Shows top 5 recent bookings on home screen
- Displays booking service, status, shop name, date/time, and amount
- Color-coded status indicators

### 4. Error Handling
- Graceful error handling for network failures
- Retry mechanisms for failed requests
- Clear error messages for users

### 5. Responsive UI
- Uses `flutter_screenutil` for responsive design
- Loading states with shimmer effects
- Pull-to-refresh functionality

## Data Flow

1. **Screen Initialization**:
   ```
   WorkerHomeScreen(userId) → WorkerHomeController(userId) → Check SharedPrefs
   ```

2. **Data Loading**:
   ```
   SharedPrefs Check → If Found: Load Cached Data
                    → If Not Found: API Call → Cache Data → Update UI
   ```

3. **Bookings Loading**:
   ```
   Worker ID Available → Fetch Worker Bookings → Display Top 5
   ```

## Repository Dependencies

- **WorkerRepository**: For fetching worker data by userId
- **UserBookingRepository**: For fetching worker bookings

## Shared Preferences Keys

- `worker_shop_name_${userId}`: Cached shop name
- `worker_id_${userId}`: Cached worker ID  
- `worker_data_loaded_${userId}`: Flag indicating data is cached

## Error States

- Network connectivity issues
- Invalid userId
- Worker not found
- Booking fetch failures

All errors display user-friendly messages with retry options.