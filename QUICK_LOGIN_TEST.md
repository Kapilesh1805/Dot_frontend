# 🧪 Quick Login Test Guide

## Demo Mode - Use Any of These Emails to Test

### ✅ Super Admin (All 5 Dashboard Pages)
```
Email: admin@example.com
Password: (any)
Role: Super Admin
Pages: Home, Therapists, Children, Reports, Settings
```

```
Email: admin.user@gmail.com
Password: (any)
Role: Super Admin
```

```
Email: administrator@dot.app
Password: (any)
Role: Super Admin
```

---

### ✅ Therapist (3 Dashboard Pages)
```
Email: therapist@example.com
Password: (any)
Role: Therapist
Pages: Children, Activities, Reports
```

```
Email: john.therapist@mail.com
Password: (any)
Role: Therapist
```

```
Email: dr.smith.therapist@clinic.com
Password: (any)
Role: Therapist
```

---

### ✅ Child (3 Dashboard Pages)
```
Email: child@example.com
Password: (any)
Role: Child
Pages: Activities, Progress, Profile
```

```
Email: maya.child@school.edu
Password: (any)
Role: Child
```

```
Email: kid.anderson@child.app
Password: (any)
Role: Child
```

---

### ⚙️ Default (Therapist Role)
Any email without "admin", "therapist", or "child" keywords:
```
Email: user@gmail.com
Password: (any)
Role: Therapist (default)
```

```
Email: john.doe@example.com
Password: (any)
Role: Therapist (default)
```

---

## 🎯 Test Checklist

### Test 1: Login as Super Admin
- [ ] Enter: `admin@example.com` + any password
- [ ] Click LOGIN
- [ ] Wait for spinner (500ms)
- [ ] See 5 navigation items: Home, Therapist, Children, Report, Settings
- [ ] AppBar shows "Super Admin Dashboard"
- [ ] Can tap each navigation item and page changes

### Test 2: Login as Therapist
- [ ] Enter: `therapist@example.com` + any password
- [ ] Click LOGIN
- [ ] See 3 navigation items: Children, Activities, Report
- [ ] AppBar shows "Therapist Dashboard"
- [ ] Only these 3 pages available

### Test 3: Login as Child
- [ ] Enter: `child@example.com` + any password
- [ ] Click LOGIN
- [ ] See 3 navigation items: Activities, Progress, Profile
- [ ] AppBar shows "Child Dashboard"
- [ ] Only these 3 pages available

### Test 4: Default Role
- [ ] Enter: `user@gmail.com` + any password
- [ ] Click LOGIN
- [ ] Gets Therapist role (default)
- [ ] See 3 pages like Therapist role

### Test 5: Logout
- [ ] Login with any email
- [ ] See Dashboard
- [ ] Tap [LOGOUT] button in AppBar
- [ ] Dialog: "Are you sure you want to logout?"
- [ ] Tap [Logout] to confirm
- [ ] Back to LoginPage with empty fields

### Test 6: Mobile Responsive
- [ ] Test on phone size (≤600px width)
- [ ] Test on tablet size (600-1000px width)
- [ ] Test on desktop size (>1000px width)
- [ ] All buttons and text should be readable
- [ ] Navigation bar should adjust to screen size

---

## 💡 What to Tell Backend Team

**When backend is ready, just implement these endpoints:**

### 1. POST /auth/login
**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (Success):**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "userId": "user_123",
    "userName": "John Doe",
    "userEmail": "john@example.com",
    "role": "therapist"
  }
}
```

**Response (Failure):**
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

**Important: Role must be exactly one of:**
- `"super_admin"`
- `"therapist"`
- `"children"`

---

### 2. POST /auth/register (Already Has Role Selection in Create Account)
**Request:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "role": "therapist"
}
```

**Response:**
```json
{
  "success": true,
  "message": "User registered successfully"
}
```

---

### 3. POST /auth/logout
**Response:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

## 📝 Implementation Notes

- **Password validation**: Can be any string in demo mode
- **Email validation**: Can be any string in demo mode
- **Role assignment**: Based on email pattern (case-insensitive):
  - Contains "admin" → Super Admin
  - Contains "therapist" → Therapist
  - Contains "child" → Child
  - Anything else → Therapist (default)
- **Token**: Generated on the fly (no validation needed)
- **No database required**: For demo testing

---

## 🔄 After Backend is Ready

1. Backend team implements the 3 endpoints above
2. Frontend dev uncomments API call in `auth_provider.dart` login method
3. No other code changes needed!
4. All role-based routing automatically works with real data

---

## ❓ Troubleshooting

**Q: Login not working?**
A: Check you're connected to backend or use demo mode (current state)

**Q: Doesn't redirect to Dashboard?**
A: Try these emails to trigger demo mode:
   - `admin@example.com` (Super Admin)
   - `therapist@example.com` (Therapist)
   - `child@example.com` (Child)

**Q: Not showing correct pages?**
A: Verify email contains the role keyword ("admin", "therapist", "child")

**Q: Can't logout?**
A: Tap [LOGOUT] button in AppBar header (top right)

---

## 📱 Expected Screens

### Login Screen
- Email field
- Password field
- Remember me checkbox
- LOGIN button
- Create Account link
- Forgot Password link

### Super Admin Dashboard
```
┌─ Home Dashboard
├─ Therapists Page
├─ Children Page
├─ Reports Page
└─ Settings Page
```

### Therapist Dashboard
```
┌─ Children Page
├─ Activities Page
└─ Reports Page
```

### Child Dashboard
```
┌─ Activities Page
├─ Progress Page
└─ Profile Page
```

---

## 🎉 You're All Set!

Just login with any email containing "admin", "therapist", or "child" and you'll be automatically routed to the correct dashboard with all pages working!
