# Staff BMG - Technical Staff Application Implementation Guide

## Overview
This application is designed specifically for **Technical Staff (Technicians)**. It provides a streamlined interface for:
- Attendance tracking (Check-in/Check-out)
- Task/Job management (Viewing assigned tickets and updating status)
- Digital Identification

## Architecture

### 1. **Data Models** (`lib/models/staff_model.dart`)
- `StaffModel`: Represents technician information (name, phone, designation, etc.)
- `LoginResponse`: Wraps staff data and the JWT authentication token.

### 2. **State Management** (`lib/providers/auth_provider.dart`)
- Uses the **Provider** package for global state.
- Manages authentication persistence using **SharedPreferences**.
- Core properties: `isLoggedIn`, `staff`, `token`.

### 3. **Authentication Flow**

```
LoginScreen (Phone Entry)
    ↓
OtpScreen (OTP Verification)
    ↓
Backend API Call (verifyOtp)
    ↓
Save to AuthProvider (setLoginResponse)
    ↓
TechnicianDashboardScreen
```

## Backend Integration

### API Configuration
All endpoints are centralized in `lib/config/api_config.dart`. Update the `baseUrl` and other endpoints here to match your environment.

```dart
static const String baseUrl = 'https://backend.bmgtelecom.com/api/staff';
```

### Authentication Service (`lib/services/auth_api_service.dart`)
Handles OTP generation and verification. The `verifyOtp` method returns a `LoginResponse` containing the JWT token.

### Job Service (`lib/services/jobs_api_service.dart`)
Handles fetching assigned jobs (`getMyJobs`) and updating ticket statuses (`updateTicketStatus`). It also includes the `AttendanceApiService` for check-in/out logic.

## Key Features

### Attendance Management
Staff can check in and out from the "Quick Actions" section of the dashboard. This sends an ISO-8601 timestamp to the backend.

### Task Management
The "My Tasks" section displays a list of tickets. Staff can view details and use the "Update Status" button to transition tickets (e.g., from `Open` to `In Progress` or `Resolved`).

### Digital ID Card
Displays a premium, verified identification card for the technician, including their Staff ID and designation.

## Persistence
User sessions are automatically persisted. On app launch, `main.dart` calls `initializeAuth()` to restore the session from local storage.

## Logout
Clears all local storage and redirects the user back to the `LoginScreen`.

## File Structure

```
lib/
├── main.dart                                    # App entry & global routing
├── config/
│   └── api_config.dart                         # API endpoints & constants
├── models/
│   ├── staff_model.dart                        # Data models for staff
│   └── job_model.dart                          # Data models for tasks
├── providers/
│   └── auth_provider.dart                      # Authentication state
├── services/
│   ├── auth_api_service.dart                   # Auth API calls
│   └── jobs_api_service.dart                   # Jobs & Attendance API calls
└── screens/
    ├── login_screen.dart                       # Phone entry
    ├── otp_screen.dart                         # OTP verification
    ├── technician_dashboard_screen.dart        # Main technician portal
    ├── id_card_screen.dart                     # Digital ID display
    └── profile_screen.dart                     # Profile management
```

## Maintenance & Updates
- **Adding Features**: Most UI additions should be made within `technician_dashboard_screen.dart`.
- **API Changes**: Update `StaffModel` or `JobModel` if the backend response schema changes.
- **Styling**: The app uses a consistent `deepPurple` theme defined in `main.dart`.
