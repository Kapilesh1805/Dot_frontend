# DOT App - Backend Implementation Guide

## Overview
This document provides a comprehensive guide for implementing backend services and APIs for the DOT (Developmental Occupational Therapy) Flutter application. It covers all integration points, data models, and implementation strategies.

---

## Table of Contents
1. [Architecture Overview](#architecture-overview)
2. [Core API Endpoints](#core-api-endpoints)
3. [Authentication & Authorization](#authentication--authorization)
4. [Database Models](#database-models)
5. [Data Upload & Storage](#data-upload--storage)
6. [Real-time Communication](#real-time-communication)
7. [Error Handling](#error-handling)
8. [Implementation Checklist](#implementation-checklist)

---

## Architecture Overview

### Tech Stack Recommendations
- **Framework**: Node.js + Express or Django/FastAPI
- **Database**: PostgreSQL (primary) + Redis (caching)
- **Storage**: AWS S3 or Azure Blob Storage
- **Real-time**: WebSockets (Socket.io or native)
- **Authentication**: JWT + OAuth2
- **API Style**: RESTful with JSON

### System Architecture Diagram
```
Frontend (Flutter App)
         ↓
  API Gateway/Load Balancer
         ↓
  REST API Service
    ├── Auth Service
    ├── Dashboard Service
    ├── Activity Service
    ├── User Management Service
    └── Notification Service
         ↓
   PostgreSQL Database
   Redis Cache
   File Storage (S3/Blob)
```

---

## Core API Endpoints

### Authentication Endpoints

#### 1. User Registration
```
POST /api/v1/auth/register
Content-Type: application/json

Request:
{
  "email": "user@example.com",
  "password": "securePassword123",
  "name": "John Doe",
  "role": "parent|therapist|child",
  "phoneNumber": "+1234567890"
}

Response (201):
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "userId": "uuid",
    "email": "user@example.com",
    "token": "jwt_token"
  }
}
```

#### 2. User Login
```
POST /api/v1/auth/login
Content-Type: application/json

Request:
{
  "email": "user@example.com",
  "password": "securePassword123"
}

Response (200):
{
  "success": true,
  "data": {
    "userId": "uuid",
    "token": "jwt_token",
    "refreshToken": "refresh_token",
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "role": "parent",
      "name": "John Doe"
    }
  }
}
```

#### 3. Refresh Token
```
POST /api/v1/auth/refresh
Content-Type: application/json

Request:
{
  "refreshToken": "refresh_token"
}

Response (200):
{
  "success": true,
  "data": {
    "token": "new_jwt_token"
  }
}
```

#### 4. Logout
```
POST /api/v1/auth/logout
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

### User Management Endpoints

#### 1. Get User Profile
```
GET /api/v1/users/{userId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "role": "parent",
    "phoneNumber": "+1234567890",
    "profileImage": "url",
    "createdAt": "2024-01-01T00:00:00Z",
    "updatedAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 2. Update User Profile
```
PUT /api/v1/users/{userId}
Authorization: Bearer jwt_token
Content-Type: application/json

Request:
{
  "name": "Jane Doe",
  "phoneNumber": "+9876543210",
  "profileImage": "base64_or_url"
}

Response (200):
{
  "success": true,
  "data": { /* updated user object */ }
}
```

#### 3. List Child Users (for parents/therapists)
```
GET /api/v1/users/children?parentId={parentId}&role=child
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "Child Name",
      "age": 8,
      "profileImage": "url"
    }
  ],
  "pagination": {
    "total": 5,
    "page": 1,
    "limit": 10
  }
}
```

---

### Dashboard Endpoints

#### 1. Get Dashboard Data
```
GET /api/v1/dashboard?childId={childId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "stats": {
      "totalActivities": 45,
      "completedActivities": 38,
      "averageProgress": 84,
      "thisWeekActivities": 12
    },
    "recentActivities": [
      {
        "id": "uuid",
        "name": "Balance Walk",
        "category": "gross_motor",
        "status": "completed",
        "date": "2024-01-15",
        "duration": "20 mins"
      }
    ],
    "upcomingActivities": [
      { /* activity object */ }
    ]
  }
}
```

---

### Activity Management Endpoints

#### 1. Create Activity
```
POST /api/v1/activities
Authorization: Bearer jwt_token
Content-Type: multipart/form-data

Request:
{
  "name": "Balance Walk",
  "description": "Activity for balance improvement",
  "category": "gross_motor",
  "difficulty": "easy",
  "steps": ["Step 1", "Step 2", "Step 3"],
  "modifications": ["Modification 1", "Modification 2"],
  "duration": "20 mins",
  "media": [file],
  "targetAreas": ["balance", "coordination"]
}

Response (201):
{
  "success": true,
  "data": {
    "id": "uuid",
    "name": "Balance Walk",
    "createdAt": "2024-01-01T00:00:00Z"
  }
}
```

#### 2. Get All Activities
```
GET /api/v1/activities?category=gross_motor&difficulty=easy&page=1&limit=10
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "Balance Walk",
      "description": "...",
      "category": "gross_motor",
      "difficulty": "easy",
      "imageUrl": "url",
      "videoUrl": "url",
      "duration": "20 mins"
    }
  ],
  "pagination": {
    "total": 45,
    "page": 1,
    "limit": 10,
    "pages": 5
  }
}
```

#### 3. Get Activity Details
```
GET /api/v1/activities/{activityId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "id": "uuid",
    "name": "Balance Walk",
    "description": "...",
    "category": "gross_motor",
    "difficulty": "easy",
    "steps": ["Step 1", "Step 2"],
    "modifications": ["Modification 1"],
    "duration": "20 mins",
    "mediaFiles": [
      {
        "id": "uuid",
        "type": "image",
        "url": "url"
      }
    ],
    "targetAreas": ["balance", "coordination"]
  }
}
```

#### 4. Update Activity
```
PUT /api/v1/activities/{activityId}
Authorization: Bearer jwt_token
Content-Type: multipart/form-data

Request: (same as Create Activity)

Response (200): { /* updated activity */ }
```

#### 5. Delete Activity
```
DELETE /api/v1/activities/{activityId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "message": "Activity deleted successfully"
}
```

---

### Child Activity Progress Endpoints

#### 1. Assign Activity to Child
```
POST /api/v1/child-activities
Authorization: Bearer jwt_token
Content-Type: application/json

Request:
{
  "childId": "uuid",
  "activityId": "uuid",
  "assignedDate": "2024-01-15",
  "dueDate": "2024-01-20",
  "notes": "Focus on balance"
}

Response (201):
{
  "success": true,
  "data": {
    "id": "uuid",
    "status": "pending",
    "assignedDate": "2024-01-15"
  }
}
```

#### 2. Get Child's Activities
```
GET /api/v1/child-activities?childId={childId}&status=all
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "pending": [
      {
        "id": "uuid",
        "activity": { /* activity object */ },
        "assignedDate": "2024-01-15",
        "dueDate": "2024-01-20"
      }
    ],
    "inProgress": [ /* ... */ ],
    "completed": [ /* ... */ ]
  }
}
```

#### 3. Update Activity Progress
```
PUT /api/v1/child-activities/{childActivityId}
Authorization: Bearer jwt_token
Content-Type: application/json

Request:
{
  "status": "in_progress|completed|pending",
  "completionDate": "2024-01-18",
  "performanceNotes": "Showed good balance improvement",
  "rating": 5,
  "videoProof": "url"
}

Response (200):
{
  "success": true,
  "data": { /* updated child activity */ }
}
```

#### 4. Get Activity Submission
```
GET /api/v1/child-activities/{childActivityId}/submission
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "id": "uuid",
    "status": "completed",
    "completionDate": "2024-01-18",
    "videoUrl": "url",
    "performanceNotes": "Good effort",
    "rating": 5,
    "submittedAt": "2024-01-18T10:30:00Z"
  }
}
```

---

### Therapist Endpoints

#### 1. Get Assigned Children
```
GET /api/v1/therapists/{therapistId}/children
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "Child Name",
      "age": 8,
      "parentName": "Parent Name",
      "assignedDate": "2024-01-01",
      "progressPercentage": 75
    }
  ]
}
```

#### 2. Get Child Progress Report
```
GET /api/v1/therapists/{therapistId}/children/{childId}/progress
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "childName": "Child Name",
    "reportPeriod": "January 2024",
    "totalActivities": 20,
    "completedActivities": 18,
    "progressPercentage": 90,
    "skillsProgress": {
      "balance": 85,
      "coordination": 90,
      "strength": 75
    },
    "recommendations": "Continue with balance exercises",
    "activityHistory": [ /* ... */ ]
  }
}
```

#### 3. Add Therapy Notes
```
POST /api/v1/therapists/{therapistId}/notes
Authorization: Bearer jwt_token
Content-Type: application/json

Request:
{
  "childId": "uuid",
  "title": "Progress Check",
  "content": "Child is progressing well...",
  "noteType": "observation|recommendation|assessment"
}

Response (201):
{
  "success": true,
  "data": {
    "id": "uuid",
    "createdAt": "2024-01-15T10:00:00Z"
  }
}
```

---

### Cognitive Skills Endpoints

#### 1. Get Cognitive Skills
```
GET /api/v1/cognitive-skills
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "Memory",
      "category": "cognitive",
      "activities": [ /* activity IDs */ ],
      "description": "..."
    }
  ]
}
```

#### 2. Get Skill Progress
```
GET /api/v1/cognitive-skills/{skillId}/progress?childId={childId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "skillName": "Memory",
    "progressPercentage": 75,
    "activities": [
      {
        "id": "uuid",
        "name": "Activity Name",
        "status": "completed",
        "score": 90
      }
    ]
  }
}
```

---

### Report Endpoints

#### 1. Generate Monthly Report
```
POST /api/v1/reports/monthly
Authorization: Bearer jwt_token
Content-Type: application/json

Request:
{
  "childId": "uuid",
  "month": "2024-01",
  "includeMetrics": true,
  "includeRecommendations": true
}

Response (201):
{
  "success": true,
  "data": {
    "reportId": "uuid",
    "generatedAt": "2024-01-31T00:00:00Z",
    "reportUrl": "url"
  }
}
```

#### 2. Get Report
```
GET /api/v1/reports/{reportId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": {
    "id": "uuid",
    "childName": "Child Name",
    "reportPeriod": "January 2024",
    "summary": "...",
    "metrics": { /* metrics object */ },
    "recommendations": [ /* ... */ ],
    "downloadUrl": "url"
  }
}
```

---

### Alert & Notification Endpoints

#### 1. Get Alerts
```
GET /api/v1/alerts?status=unread
Authorization: Bearer jwt_token

Response (200):
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "type": "activity_due|milestone_reached|low_progress",
      "title": "Activity Due",
      "message": "Balance Walk is due today",
      "relatedEntity": {
        "type": "activity",
        "id": "uuid"
      },
      "read": false,
      "createdAt": "2024-01-15T10:00:00Z"
    }
  ]
}
```

#### 2. Mark Alert as Read
```
PUT /api/v1/alerts/{alertId}/read
Authorization: Bearer jwt_token

Response (200):
{
  "success": true
}
```

#### 3. Delete Alert
```
DELETE /api/v1/alerts/{alertId}
Authorization: Bearer jwt_token

Response (200):
{
  "success": true
}
```

---

## Authentication & Authorization

### JWT Token Structure
```
Header:
{
  "alg": "HS256",
  "typ": "JWT"
}

Payload:
{
  "userId": "uuid",
  "email": "user@example.com",
  "role": "parent|therapist|child",
  "iat": 1673000000,
  "exp": 1673086400,
  "iss": "dot-app"
}

Signature: HMACSHA256(...)
```

### Role-Based Access Control (RBAC)

| Endpoint | Parent | Therapist | Child |
|----------|--------|-----------|-------|
| `/users/{id}` | Own only | Own only | Own only |
| `/activities` | GET | GET, POST | GET |
| `/child-activities` | Own children | Assigned children | Own |
| `/reports` | Own children | Assigned children | Own |
| `/cognitive-skills` | Own children | All | View assigned |
| `/therapists/*/progress` | Read own children | Read assigned | N/A |

### Implementation Steps
1. Verify JWT token signature
2. Extract user role and userId from token
3. Check endpoint permissions against role
4. Apply data filtering based on role (e.g., parents only see own children)
5. Return 403 Forbidden for unauthorized access

---

## Database Models

### User Model
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  role ENUM('parent', 'therapist', 'admin', 'child') NOT NULL,
  phone_number VARCHAR(20),
  profile_image_url TEXT,
  last_login TIMESTAMP,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Child Model
```sql
CREATE TABLE children (
  id UUID PRIMARY KEY,
  parent_id UUID NOT NULL REFERENCES users(id),
  name VARCHAR(255) NOT NULL,
  date_of_birth DATE,
  gender ENUM('male', 'female', 'other'),
  profile_image_url TEXT,
  medical_history TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE child_therapist_assignments (
  id UUID PRIMARY KEY,
  child_id UUID NOT NULL REFERENCES children(id),
  therapist_id UUID NOT NULL REFERENCES users(id),
  assigned_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  notes TEXT,
  is_active BOOLEAN DEFAULT true
);
```

### Activity Model
```sql
CREATE TABLE activities (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  category VARCHAR(100) NOT NULL, -- gross_motor, fine_motor, cognitive, etc.
  difficulty VARCHAR(50) NOT NULL, -- easy, medium, hard
  duration VARCHAR(50),
  created_by_id UUID REFERENCES users(id),
  is_template BOOLEAN DEFAULT false,
  is_published BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_steps (
  id UUID PRIMARY KEY,
  activity_id UUID NOT NULL REFERENCES activities(id),
  step_number INTEGER,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_modifications (
  id UUID PRIMARY KEY,
  activity_id UUID NOT NULL REFERENCES activities(id),
  modification_text TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_media (
  id UUID PRIMARY KEY,
  activity_id UUID NOT NULL REFERENCES activities(id),
  media_type ENUM('image', 'video', 'document'),
  media_url TEXT NOT NULL,
  file_size BIGINT,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_target_areas (
  id UUID PRIMARY KEY,
  activity_id UUID NOT NULL REFERENCES activities(id),
  target_area VARCHAR(100), -- balance, coordination, strength, etc.
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Child Activity Assignment Model
```sql
CREATE TABLE child_activity_assignments (
  id UUID PRIMARY KEY,
  child_id UUID NOT NULL REFERENCES children(id),
  activity_id UUID NOT NULL REFERENCES activities(id),
  assigned_by_id UUID REFERENCES users(id),
  status ENUM('pending', 'in_progress', 'completed', 'skipped') DEFAULT 'pending',
  assigned_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  due_date DATE,
  completed_date TIMESTAMP,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE activity_submissions (
  id UUID PRIMARY KEY,
  child_activity_id UUID NOT NULL REFERENCES child_activity_assignments(id),
  submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  video_url TEXT,
  image_url TEXT,
  performance_notes TEXT,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  time_spent_minutes INTEGER,
  difficulty_feedback VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Progress & Metrics Model
```sql
CREATE TABLE progress_metrics (
  id UUID PRIMARY KEY,
  child_id UUID NOT NULL REFERENCES children(id),
  metric_type VARCHAR(100), -- completion_rate, skill_progress, etc.
  metric_value DECIMAL(5,2),
  period_start_date DATE,
  period_end_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE skill_progress (
  id UUID PRIMARY KEY,
  child_id UUID NOT NULL REFERENCES children(id),
  skill_name VARCHAR(100),
  progress_percentage DECIMAL(5,2),
  last_activity_date TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Cognitive Skills Model
```sql
CREATE TABLE cognitive_skills (
  id UUID PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  category VARCHAR(100),
  icon_url TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE skill_activities (
  id UUID PRIMARY KEY,
  cognitive_skill_id UUID NOT NULL REFERENCES cognitive_skills(id),
  activity_id UUID NOT NULL REFERENCES activities(id),
  order_index INTEGER
);
```

### Reports Model
```sql
CREATE TABLE reports (
  id UUID PRIMARY KEY,
  child_id UUID NOT NULL REFERENCES children(id),
  generated_by_id UUID REFERENCES users(id),
  report_type VARCHAR(50), -- monthly, quarterly, custom
  report_period_start DATE,
  report_period_end DATE,
  summary TEXT,
  recommendations TEXT,
  file_url TEXT,
  generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Alerts Model
```sql
CREATE TABLE alerts (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  alert_type VARCHAR(50), -- activity_due, milestone_reached, low_progress
  title VARCHAR(255),
  message TEXT,
  related_entity_type VARCHAR(50), -- activity, child, assignment
  related_entity_id UUID,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  read_at TIMESTAMP
);
```

---

## Data Upload & Storage

### File Upload Strategy

#### 1. Image Upload
```javascript
POST /api/v1/upload/image
Authorization: Bearer jwt_token
Content-Type: multipart/form-data

Request:
- file: Binary image file (jpg, png, gif)
- entityType: 'activity' | 'profile' | 'submission'
- entityId: UUID

Response (200):
{
  "success": true,
  "data": {
    "fileId": "uuid",
    "url": "https://storage.example.com/images/...",
    "thumbnailUrl": "https://storage.example.com/images/thumbs/..."
  }
}
```

#### 2. Video Upload
```javascript
POST /api/v1/upload/video
Authorization: Bearer jwt_token
Content-Type: multipart/form-data

Request:
- file: Binary video file (mp4, mov, avi)
- entityType: 'activity' | 'submission'
- entityId: UUID

Response (200):
{
  "success": true,
  "data": {
    "fileId": "uuid",
    "url": "https://storage.example.com/videos/...",
    "duration": 120, // seconds
    "thumbnail": "https://storage.example.com/videos/..."
  }
}
```

### Storage Service Implementation

#### AWS S3 Configuration
```javascript
const AWS = require('aws-sdk');
const s3 = new AWS.S3({
  accessKeyId: process.env.AWS_ACCESS_KEY_ID,
  secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
  region: process.env.AWS_REGION
});

async function uploadFile(file, bucket, key) {
  const params = {
    Bucket: bucket,
    Key: key,
    Body: file.buffer,
    ContentType: file.mimetype,
    ACL: 'public-read'
  };
  return s3.upload(params).promise();
}
```

#### Azure Blob Storage Configuration
```javascript
const { BlobServiceClient } = require("@azure/storage-blob");

const blobServiceClient = BlobServiceClient.fromConnectionString(
  process.env.AZURE_STORAGE_CONNECTION_STRING
);

async function uploadFile(file, containerName, blobName) {
  const containerClient = blobServiceClient.getContainerClient(containerName);
  const blockBlobClient = containerClient.getBlockBlobClient(blobName);
  await blockBlobClient.upload(file.buffer, file.buffer.length);
}
```

### File Organization Structure
```
storage/
├── activities/
│   ├── {activityId}/
│   │   ├── images/
│   │   │   ├── image1.jpg
│   │   │   └── image2.jpg
│   │   └── videos/
│   │       └── demo.mp4
├── submissions/
│   ├── {assignmentId}/
│   │   ├── video_proof.mp4
│   │   └── completion_image.jpg
├── profiles/
│   ├── {userId}/
│   │   └── profile.jpg
└── reports/
    ├── {reportId}/
    │   └── report.pdf
```

---

## Real-time Communication

### WebSocket Implementation

#### Connection
```javascript
// Server Side (Node.js with Socket.io)
const io = require('socket.io')(server, {
  cors: { origin: '*' }
});

io.use((socket, next) => {
  const token = socket.handshake.auth.token;
  jwt.verify(token, process.env.JWT_SECRET, (err, decoded) => {
    if (err) return next(new Error('Authentication failed'));
    socket.userId = decoded.userId;
    next();
  });
});

io.on('connection', (socket) => {
  console.log(`User ${socket.userId} connected`);
  
  // Join user-specific room
  socket.join(`user:${socket.userId}`);
  
  // Handle events
  socket.on('activity_submission', (data) => {
    // Broadcast to therapist
    io.to(`user:${data.therapistId}`).emit('new_submission', data);
  });
});
```

#### Client Side (Flutter)
```dart
// Using socket_io_client package
import 'package:socket_io_client/socket_io_client.dart' as IO;

class WebSocketService {
  late IO.Socket socket;

  void connect(String token) {
    socket = IO.io('https://api.example.com', IO.SocketIoClientOption()
      ..auth = {'token': token}
      ..reconnection = true
      ..reconnectionDelay = 1000
      ..reconnectionDelayMax = 5000);

    socket.on('connect', (_) {
      print('Connected');
    });

    socket.on('new_submission', (data) {
      // Handle new submission notification
      notifyListeners();
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
```

### Real-time Events

| Event | Sender | Receiver | Payload |
|-------|--------|----------|---------|
| `activity_assigned` | Therapist | Parent/Child | `{childId, activityId, dueDate}` |
| `activity_completed` | Child | Parent/Therapist | `{childId, activityId, timestamp}` |
| `progress_update` | System | Parent/Therapist | `{childId, progressPercentage}` |
| `message_sent` | Any | Any | `{from, to, message, timestamp}` |
| `alert_notification` | System | User | `{alertId, title, message}` |

---

## Error Handling

### Standard Error Response Format
```json
{
  "success": false,
  "error": {
    "code": "ACTIVITY_NOT_FOUND",
    "message": "The requested activity was not found",
    "status": 404,
    "timestamp": "2024-01-15T10:30:00Z",
    "requestId": "req_123456"
  }
}
```

### Error Codes

| Code | Status | Description | Action |
|------|--------|-------------|--------|
| `INVALID_CREDENTIALS` | 401 | Wrong email/password | Retry login |
| `TOKEN_EXPIRED` | 401 | JWT token expired | Refresh token |
| `UNAUTHORIZED` | 403 | No permission | Check role |
| `RESOURCE_NOT_FOUND` | 404 | Resource doesn't exist | Check ID |
| `VALIDATION_ERROR` | 400 | Invalid input | Fix input data |
| `CONFLICT` | 409 | Resource already exists | Use existing |
| `RATE_LIMITED` | 429 | Too many requests | Wait and retry |
| `INTERNAL_ERROR` | 500 | Server error | Retry later |

### Error Handling in Flutter
```dart
Future<ActivityDetails> fetchActivity(String id) async {
  try {
    final response = await http.get(
      Uri.parse('$apiUrl/activities/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return ActivityDetails.fromJson(json.decode(response.body)['data']);
    } else if (response.statusCode == 404) {
      throw ActivityNotFoundException('Activity not found');
    } else if (response.statusCode == 401) {
      // Refresh token and retry
      await refreshToken();
      return fetchActivity(id);
    } else {
      throw ApiException('Failed to fetch activity: ${response.statusCode}');
    }
  } on SocketException {
    throw NetworkException('No internet connection');
  } catch (e) {
    throw UnexpectedException('Unexpected error: $e');
  }
}
```

---

## Implementation Checklist

### Phase 1: Core Setup (Week 1-2)
- [ ] Set up backend project structure
- [ ] Configure database (PostgreSQL)
- [ ] Set up JWT authentication
- [ ] Implement user registration/login
- [ ] Create user management endpoints

### Phase 2: Activity Management (Week 3-4)
- [ ] Create activity CRUD endpoints
- [ ] Implement media upload service
- [ ] Set up file storage (S3/Blob)
- [ ] Create activity categorization
- [ ] Build activity search/filter

### Phase 3: Child Management (Week 5-6)
- [ ] Create child assignment endpoints
- [ ] Build therapist-child linking
- [ ] Implement progress tracking
- [ ] Create submission endpoints
- [ ] Build rating system

### Phase 4: Analytics & Reports (Week 7-8)
- [ ] Build progress metrics calculation
- [ ] Implement report generation
- [ ] Create skill tracking
- [ ] Build cognitive skills mapping
- [ ] Create analytics endpoints

### Phase 5: Notifications & Communication (Week 9)
- [ ] Set up WebSocket server
- [ ] Implement alert system
- [ ] Create notification endpoints
- [ ] Build real-time updates
- [ ] Create alert scheduling

### Phase 6: Testing & Deployment (Week 10)
- [ ] Unit test all endpoints
- [ ] Integration testing
- [ ] Load testing
- [ ] Security audit
- [ ] API documentation
- [ ] Deploy to staging
- [ ] Deploy to production

### Phase 7: Monitoring (Ongoing)
- [ ] Set up error tracking (Sentry)
- [ ] Configure logging (ELK Stack)
- [ ] Monitor API performance
- [ ] Track database queries
- [ ] Set up alerts for failures

---

## Deployment & Monitoring

### Environment Variables
```bash
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/dot_app
REDIS_URL=redis://localhost:6379

# Authentication
JWT_SECRET=your_jwt_secret_key
JWT_EXPIRY=24h
REFRESH_TOKEN_EXPIRY=7d

# Storage
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_REGION=us-east-1
S3_BUCKET=dot-app-storage

# API
API_PORT=3000
NODE_ENV=production
API_URL=https://api.example.com

# CORS
CORS_ORIGIN=https://app.example.com

# Email
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email
SMTP_PASS=your_password
```

### Docker Deployment
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 3000

CMD ["node", "server.js"]
```

### Health Check Endpoint
```
GET /api/v1/health
Response (200):
{
  "status": "healthy",
  "timestamp": "2024-01-15T10:30:00Z",
  "database": "connected",
  "redis": "connected",
  "version": "1.0.0"
}
```

---

## Quick Reference for Frontend Integration

### Common API Patterns

#### 1. Load Activities
```dart
// Frontend Call
final activities = await apiClient.getActivities(
  category: 'gross_motor',
  difficulty: 'easy',
  page: 1
);

// Backend Processes
1. Validate token
2. Check user role
3. Query database with filters
4. Apply pagination
5. Return data
```

#### 2. Submit Activity Completion
```dart
// Frontend Call
await apiClient.submitActivityCompletion(
  childActivityId: 'uuid',
  videoFile: File('path'),
  performanceNotes: 'Great effort!',
  rating: 5
);

// Backend Processes
1. Validate token
2. Check child ownership
3. Upload video to storage
4. Update assignment status
5. Calculate progress
6. Trigger notifications
7. Return confirmation
```

#### 3. Get Child Progress
```dart
// Frontend Call
final progress = await apiClient.getChildProgress(childId);

// Backend Processes
1. Validate token
2. Check authorization (parent/therapist)
3. Calculate metrics
4. Aggregate data
5. Return progress report
```

---

## Support & Maintenance

### API Version Management
- Always version endpoints: `/api/v1/`, `/api/v2/`
- Maintain backward compatibility for 6 months
- Document deprecations 3 months in advance

### Rate Limiting
```
- Public endpoints: 100 requests/minute
- Authenticated endpoints: 1000 requests/minute
- File uploads: 10 requests/minute
```

### Logging & Monitoring
- Log all API requests and responses
- Track performance metrics (response time, error rate)
- Set up alerts for failures
- Monitor database performance
- Track file storage usage

---

## Conclusion

This implementation guide provides a comprehensive roadmap for building the DOT app backend. Follow the phases sequentially, test thoroughly at each stage, and maintain good documentation throughout development.

For questions or updates, refer to the main README.md or contact the development team.

---

**Last Updated:** January 2025
**Status:** Ready for Implementation
**Version:** 1.0
