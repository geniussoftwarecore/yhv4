# Vehicle API Integration Fix

## Summary
Fixed the TODO comment in `VehicleProvider` to replace mock API calls with actual backend API integration.

## Changes Made

### 1. Created Vehicle Repository
**File**: `frontend/yaman_hybrid_flutter_app/lib/core/api/repositories/vehicle_repository.dart`

- Implements proper API communication for vehicle management
- Methods:
  - `getVehicles()` - Fetches all vehicles with optional filters
  - `getVehicle(id)` - Fetches a single vehicle by ID
  - `getCustomerVehicles(customerId)` - Fetches vehicles for a specific customer
- Includes error handling with Arabic error messages
- Uses Dio for HTTP communication

### 2. Updated VehicleProvider
**File**: `frontend/yaman_hybrid_flutter_app/lib/features/inspections/presentation/providers/vehicle_provider.dart`

**Before:**
```dart
// Mock data initialization
VehicleProvider() {
  _initializeMockData();
}

Future<void> loadVehicles() async {
  try {
    // TODO: Replace with actual API call
    await Future.delayed(const Duration(milliseconds: 500));
    // ...
  }
}
```

**After:**
```dart
// Constructor with dependency injection
VehicleProvider({required VehicleRepository vehicleRepository})
    : _vehicleRepository = vehicleRepository;

Future<void> loadVehicles() async {
  try {
    _allVehicles = await _vehicleRepository.getVehicles();
    // ...
  }
}
```

### 3. Added Repository Provider
**File**: `frontend/yaman_hybrid_flutter_app/lib/core/providers/repository_providers.dart`

Added `vehicleRepositoryProvider` for dependency injection:
```dart
final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return VehicleRepository(dio);
});
```

## How to Use

### Option 1: With Provider Package (Recommended for VehicleProvider)
```dart
// Create provider instance
final vehicleRepo = VehicleRepository(dioInstance);
final vehicleProvider = VehicleProvider(vehicleRepository: vehicleRepo);

// Load vehicles
await vehicleProvider.loadVehicles();

// Access vehicles
final vehicles = vehicleProvider.allVehicles;
```

### Option 2: With Riverpod
```dart
// Use the repository provider directly
final vehicleRepository = ref.watch(vehicleRepositoryProvider);

// Fetch vehicles
final vehicles = await vehicleRepository.getVehicles();
```

## API Endpoints

The integration uses the Inspection Service (Port 8007):
- `GET /api/v1/vehicles` - Get all vehicles
- `GET /api/v1/vehicles/{id}` - Get single vehicle

## Error Handling

The repository includes error handling for:
- Connection timeouts
- 404 Not Found errors
- General network errors
- All errors are returned with Arabic messages

## Benefits

✅ Removed mock data delays
✅ Real API integration with actual backend
✅ Proper error handling
✅ Dependency injection for testability
✅ Follows project patterns (Dio + Repository)
✅ Consistent with other repositories in the project