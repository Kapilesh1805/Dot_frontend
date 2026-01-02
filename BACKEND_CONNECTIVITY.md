# 🔗 Backend Connectivity Guide

## Overview
This document provides a complete mapping of all frontend files and their corresponding API endpoints/keys for backend connectivity. Backend developers can use this to understand exactly which endpoints are being called and where to implement them.

---

## 📁 File Structure & API Endpoints

### Authentication Services
**File:** `lib/shared/services/auth_provider.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Login | POST | `/auth/login` | `{ email, password }` | `{ success, token, userId, userName, userEmail, role }` |
| Register | POST | `/auth/register` | `{ name, email, password, role }` | `{ success, message }` |
| Logout | POST | `/auth/logout` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/shared/services/auth_provider.dart
// Method: login()
// Line: Search for "Future<void> login("

// Method: register()
// Line: Search for "Future<void> register("

// Method: logout()
// Line: Search for "Future<void> logout("
```

---

### Therapist Management
**File:** `lib/features/dashboard/presentation/pages/dashboard_therapist.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get All Therapists | GET | `/therapists` | `{}` | `{ success, data: [{ id, name, email, experience, joinDate, phone }] }` |
| Add Therapist | POST | `/therapists` | `{ name, email, experience, joinDate, phone }` | `{ success, data: { id, name, email, experience, joinDate, phone } }` |
| Update Therapist | PUT | `/therapists/{id}` | `{ name, email, experience, joinDate, phone }` | `{ success, data: { id, name, email, experience, joinDate, phone } }` |
| Delete Therapist | DELETE | `/therapists/{id}` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_therapist.dart
// Add Therapist Dialog: Search for "Add Therapist" button
// Edit Therapist Dialog: Search for "Edit Therapist" button
// Delete: Search for "removeTherapist()" function
```

**Provider Location:**
```dart
// File: lib/features/dashboard/presentation/providers/therapist_child_provider.dart
// Methods: addTherapist(), updateTherapist(), removeTherapist()
```

---

### Child Management
**File:** `lib/features/dashboard/presentation/pages/dashboard_child.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get All Children | GET | `/children` | `{}` | `{ success, data: [{ id, name, age, gender, grade, parentName, parentContact }] }` |
| Add Child | POST | `/children` | `{ name, age, gender, grade, parentName, parentContact }` | `{ success, data: { id, name, age, gender, grade, parentName, parentContact } }` |
| Update Child | PUT | `/children/{id}` | `{ name, age, gender, grade, parentName, parentContact }` | `{ success, data: { id, name, age, gender, grade, parentName, parentContact } }` |
| Delete Child | DELETE | `/children/{id}` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_child.dart
// Add Child Dialog: Search for "Add Child" button
// Edit Child Dialog: Search for "Edit Child" button
// Delete: Search for "removeChild()" function
```

**Provider Location:**
```dart
// File: lib/features/dashboard/presentation/providers/therapist_child_provider.dart
// Methods: addChild(), updateChild(), removeChild()
```

---

### Activity Management
**File:** `lib/features/dashboard/presentation/pages/dashboard_activity.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get All Activities | GET | `/activities` | `{}` | `{ success, data: [{ id, name, description, date, therapistId, childrenIds }] }` |
| Add Activity | POST | `/activities` | `{ name, description, date, therapistId, childrenIds }` | `{ success, data: { id, name, description, date, therapistId, childrenIds } }` |
| Update Activity | PUT | `/activities/{id}` | `{ name, description, date, therapistId, childrenIds }` | `{ success, data: { id, name, description, date, therapistId, childrenIds } }` |
| Delete Activity | DELETE | `/activities/{id}` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_activity.dart
// Add Activity Dialog: Search for "Add Activity" button
// Edit Activity Dialog: Search for "Edit Activity" button
// Delete: Search for "removeActivity()" function
```

**Provider Location:**
```dart
// File: lib/features/dashboard/presentation/providers/therapist_child_provider.dart
// Methods: addActivity(), updateActivity(), removeActivity()
```

---

### Reports
**File:** `lib/features/dashboard/presentation/pages/dashboard_report.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get Reports | GET | `/reports` | `{ userId, dateRange }` | `{ success, data: [{ id, title, content, date, generatedBy }] }` |
| Generate Report | POST | `/reports/generate` | `{ userId, type, startDate, endDate }` | `{ success, data: { id, title, content, date, downloadUrl } }` |
| Download Report | GET | `/reports/{id}/download` | `{}` | `Binary PDF file` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_report.dart
// Generate Report: Search for "Generate Report" button
// Download: Search for "download()" function
```

---

### Alerts & Notifications
**File:** `lib/features/dashboard/presentation/pages/dashboard_alerts.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get Alerts | GET | `/alerts` | `{ userId }` | `{ success, data: [{ id, title, message, type, date, read }] }` |
| Mark as Read | PUT | `/alerts/{id}/read` | `{}` | `{ success, message }` |
| Delete Alert | DELETE | `/alerts/{id}` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_alerts.dart
// Get Alerts: Search for "getAlerts()" function
// Mark Read: Search for "markAsRead()" function
```

---

### User Profile
**File:** `lib/features/dashboard/presentation/pages/dashboard_my_account.dart`

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get User Profile | GET | `/users/{userId}` | `{}` | `{ success, data: { id, name, email, phone, role, profilePic, joinDate } }` |
| Update Profile | PUT | `/users/{userId}` | `{ name, email, phone, profilePic }` | `{ success, data: { id, name, email, phone, role, profilePic, joinDate } }` |
| Change Password | PUT | `/users/{userId}/password` | `{ oldPassword, newPassword }` | `{ success, message }` |
| Upload Profile Picture | POST | `/users/{userId}/upload-profile-pic` | `FormData: { file }` | `{ success, data: { profilePicUrl } }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_my_account.dart
// Get Profile: Search for "getProfile()" or on page load
// Update Profile: Search for "updateProfile()" button
// Change Password: Search for "changePassword()" button
```

---

### Therapist Child Activities (Therapist-specific endpoint)
**File:** `lib/features/dashboard/presentation/pages/dashboard_child.dart` (Child Activities section for therapists)

| Function | Method | Endpoint | Request | Response |
|----------|--------|----------|---------|----------|
| Get Child Activities | GET | `/children/{childId}/activities` | `{}` | `{ success, data: [{ id, name, date, status, notes }] }` |
| Assign Activity to Child | POST | `/children/{childId}/activities` | `{ activityId }` | `{ success, message }` |
| Remove Activity from Child | DELETE | `/children/{childId}/activities/{activityId}` | `{}` | `{ success, message }` |

**Implementation Location:**
```dart
// File: lib/features/dashboard/presentation/pages/dashboard_child.dart
// Search for child activities section in therapist role
```

---

## 🔑 API Keys & Configuration

### Base URL Configuration
**File:** `lib/core/constants/api_constants.dart` (Create if doesn't exist)

```dart
class ApiConstants {
  static const String baseUrl = 'https://api.dot-app.com/v1'; // Update with your backend URL
  static const String apiKey = 'your_api_key_here'; // Update with your API key
  static const Duration timeout = Duration(seconds: 30);
}
```

### Headers Configuration
**File:** `lib/shared/services/auth_provider.dart`

```dart
// Standard headers for all API calls
Map<String, String> headers = {
  'Content-Type': 'application/json',
  'Authorization': 'Bearer $token', // Token received from login
  'Accept': 'application/json',
};

// For file upload endpoints (profile picture, documents)
Map<String, String> multipartHeaders = {
  'Authorization': 'Bearer $token',
  'Accept': 'application/json',
};
```

---

## 📊 Role-Based Access

### Super Admin Endpoints
- All endpoints listed above
- Additional: User management, System analytics, Configuration

### Therapist Endpoints
- `/therapists` (GET own data only)
- `/children` (GET, POST, PUT, DELETE)
- `/activities` (GET, POST, PUT, DELETE)
- `/children/{childId}/activities` (GET, POST, DELETE)
- `/reports` (GET, POST)
- `/alerts` (GET, PUT, DELETE)
- `/users/{userId}` (GET own profile, PUT own profile)

### Child Endpoints
- `/activities` (GET - assigned activities only)
- `/reports` (GET - own reports only)
- `/alerts` (GET - own alerts only)
- `/users/{userId}` (GET own profile, PUT own profile)

---

## 🔐 Authentication Flow

### 1. Login
```
POST /auth/login
Request: { email, password }
Response: { success: true, data: { token, userId, userName, userEmail, role } }

Store token: SharedPreferences or Local Storage
```

### 2. Add Token to Requests
```
All subsequent requests must include:
Header: Authorization: Bearer <token>
```

### 3. Role-Based Routing
```
Role extracted from login response determines which pages user can access:
- super_admin → 7 pages (Home, Therapist, Children, Activity, Report, Alerts, Settings)
- therapist → 6 pages (Home, Activity, Children, Report, Alerts, Profile)
- children → 6 pages (Home, Activities, Reports, Alerts, Discover, Profile)
```

---

## 🛠️ Error Handling

### Standard Error Response Format
```json
{
  "success": false,
  "message": "Error description",
  "errorCode": "ERROR_CODE",
  "data": null
}
```

### Common HTTP Status Codes
- `200` - Success
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized (Token expired or invalid)
- `403` - Forbidden (Insufficient permissions)
- `404` - Not Found
- `500` - Internal Server Error

---

## 📋 Implementation Checklist for Backend Developer

- [ ] Implement POST `/auth/login` endpoint
- [ ] Implement POST `/auth/register` endpoint
- [ ] Implement POST `/auth/logout` endpoint
- [ ] Implement GET `/therapists` endpoint
- [ ] Implement POST `/therapists` endpoint
- [ ] Implement PUT `/therapists/{id}` endpoint
- [ ] Implement DELETE `/therapists/{id}` endpoint
- [ ] Implement GET `/children` endpoint
- [ ] Implement POST `/children` endpoint
- [ ] Implement PUT `/children/{id}` endpoint
- [ ] Implement DELETE `/children/{id}` endpoint
- [ ] Implement GET `/activities` endpoint
- [ ] Implement POST `/activities` endpoint
- [ ] Implement PUT `/activities/{id}` endpoint
- [ ] Implement DELETE `/activities/{id}` endpoint
- [ ] Implement GET `/reports` endpoint
- [ ] Implement POST `/reports/generate` endpoint
- [ ] Implement GET `/reports/{id}/download` endpoint
- [ ] Implement GET `/alerts` endpoint
- [ ] Implement PUT `/alerts/{id}/read` endpoint
- [ ] Implement DELETE `/alerts/{id}` endpoint
- [ ] Implement GET `/users/{userId}` endpoint
- [ ] Implement PUT `/users/{userId}` endpoint
- [ ] Implement PUT `/users/{userId}/password` endpoint
- [ ] Implement POST `/users/{userId}/upload-profile-pic` endpoint
- [ ] Implement GET `/children/{childId}/activities` endpoint
- [ ] Implement POST `/children/{childId}/activities` endpoint
- [ ] Implement DELETE `/children/{childId}/activities/{activityId}` endpoint

---

## 📞 Quick Reference

### Frontend API Service Locations
| Feature | Provider File | UI File |
|---------|---------------|---------|
| Authentication | `lib/shared/services/auth_provider.dart` | `lib/features/auth/presentation/pages/login_page.dart` |
| Therapists | `lib/features/dashboard/presentation/providers/therapist_child_provider.dart` | `lib/features/dashboard/presentation/pages/dashboard_therapist.dart` |
| Children | `lib/features/dashboard/presentation/providers/therapist_child_provider.dart` | `lib/features/dashboard/presentation/pages/dashboard_child.dart` |
| Activities | `lib/features/dashboard/presentation/providers/therapist_child_provider.dart` | `lib/features/dashboard/presentation/pages/dashboard_activity.dart` |
| Reports | - | `lib/features/dashboard/presentation/pages/dashboard_report.dart` |
| Alerts | - | `lib/features/dashboard/presentation/pages/dashboard_alerts.dart` |
| Profile | - | `lib/features/dashboard/presentation/pages/dashboard_my_account.dart` |

---

## 🚀 Next Steps

1. Share this document with backend team
2. Backend team implements all endpoints listed above
3. Update `baseUrl` in `ApiConstants` with actual backend URL
4. Uncomment API calls in service files (currently using demo/mock data)
5. Test authentication flow first
6. Test each feature endpoint one by one
7. Deploy both frontend and backend

---

**Document Version:** 1.0  
**Last Updated:** December 18, 2025  
**Created for:** DOT Frontend Application
