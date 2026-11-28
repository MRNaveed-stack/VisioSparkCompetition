# Campus Navigator — VisioSpark 2026 Mobile App Development Competition
**COMSATS University Islamabad — Wah Campus**  
*Specification Reference: Software Requirements Specification (SRS) Version 1.1*

---

## 🏆 Project Overview
**Campus Navigator** is a production-grade, dual-role Flutter mobile application built for the VisioSpark 2026 Mobile App Development Competition. It provides seamless campus wayfinding for students, faculty, and visitors alongside comprehensive campus mapping and administration tools for university authorities.

---

## 🚀 Key Features Implemented

### 1. Dual-Role Architecture & Role Switcher
- **User Mode (Student / Visitor)**: Section browsing, real-time live search, location previews, and GPS/simulated map navigation.
- **Admin Mode (Authorized Staff)**: Control center with live statistics, full section CRUD, location CRUD, and waypoint route studio.
- **Role Switcher**: Persistent, bidirectional toggle widget on the main navigation bar. Instant switching without application reload. Admin mode secured with PIN authorization (default demo PIN: `1234`).

### 2. Admin Module (20 Marks)
- **Section CRUD**: Create unique sections (e.g., *Testing Wing*, *Academic Blocks*), rename existing sections, and perform cascading deletions to prevent orphaned records.
- **Location CRUD**: Add, edit, and reassign locations across sections with validation for latitude/longitude, building levels, room descriptions, faculty in-charge, and search keywords.
- **Live GPS Capture**: Single-tap GPS coordinate acquisition with COMSATS Wah fallback.

### 3. Route & Waypoint Studio (Mandatory)
- **Method A (GPS Route Recording)**: Sequential GPS coordinate logging while walking campus pathways.
- **Method B (Manual Map Waypoints)**: Interactive map tap-to-place waypoints with ordering and human-readable direction step builder.

### 4. User / Visitor Module (45 Marks)
- **Section Browsing**: Live real-time stream of campus sections with location counters and icons. Handles empty state: `"No locations have been added to this section yet."`.
- **Global Search**: Substring matching across room numbers, teacher names, facilities, and tags. Handles empty search state: `"No rooms, teachers, or facilities matched your search."`.
- **Location Details Screen**: Dedicated preview with coordinates, building level, faculty details, and prominent **START NAVIGATION** CTA.

### 5. Map-Based Navigation & Offline Reliability (Mandatory)
- **Starting Point Selection**:
  - *Option 1*: Live GPS satellite lock.
  - *Option 2*: Indoor judging simulated campus locations: **Campus Main Gate**, **Admin Block Entrance**, and **Student Service Center**.
- **Interactive Map Polyline**: Renders `Starting Point → Ordered Waypoints → Destination Marker`.
- **Step-by-Step Directions**: Turn-by-turn guidance with previous/next step controls and progress tracking.
- **Offline Reliability**: Bundled campus schematic view when network tiles are unavailable. Cached repository persistence ensures 100% functionality during internet interruptions.

### 6. Optional AR / Camera Guidance Bonus
- Full-screen camera preview with real-time HUD overlays:
  - Dynamic directional compass arrows pointing to the next waypoint.
  - Next waypoint label and current navigation instruction.
  - Step progression controls (`Next Point` / `Back`).

### 7. UI/UX, Material 3 & Dark Mode (20 Marks)
- Custom Material 3 theme with professional COMSATS navy and blue palette (`#0D253F` / `#1976D2`).
- Integrated Light Mode & Dark Mode switch persisted via `SharedPreferences`.
- Responsive layout supporting standard mobile aspect ratios (360×800 dp, 412×915 dp) in portrait and landscape orientations.

---

## 🛠️ Technology Stack
- **Framework**: Flutter (SDK ^3.12.1)
- **Language**: Dart
- **State Management**: Flutter Riverpod (`flutter_riverpod: ^2.6.1`)
- **Backend / Database**: Cloud Firestore (`cloud_firestore: ^5.6.12`, `firebase_core: ^3.15.2`)
- **Map & Geolocation**: Flutter Map (`flutter_map: ^7.0.2`), LatLong2 (`latlong2: ^0.9.1`), Geolocator (`geolocator: ^13.0.4`)
- **Camera & Sensors**: Camera (`camera: ^0.11.4`), Sensors Plus (`sensors_plus: ^6.1.2`), Permission Handler
- **Local Persistence**: SharedPreferences (`shared_preferences: ^2.5.6`)

---

## 📋 Exact Competition Acceptance Test Walkthrough
The application satisfies the official 7-step judging workflow:
1. **Initial Launch**: Opens in User Mode with 3 pre-populated sections and 6 sample locations.
2. **Switch to Admin Mode**: Tap the persistent Role Switcher, enter PIN `1234`.
3. **Create Section**: Add section `"Testing Wing"`.
4. **Add Location & Route**: Add `"Lab 404"` to `"Testing Wing"` (Building: `CS Block`, Floor: `4th Floor`, Lat: `33.78470`, Lng: `72.82295`), and record waypoints in Route Studio.
5. **Switch to User Mode**: Tap User Mode on the toggle bar; `"Testing Wing"` appears immediately.
6. **View Location Details**: Tap `"Testing Wing"`, open `"Lab 404"`, verify building, floor, description, and coordinates.
7. **Navigate**: Tap **START NAVIGATION**, select **Campus Main Gate**; polyline, waypoints, and step-by-step instructions render without crashes.

## 🎨 Master Visual Design System (COMSATS Campus Navigator)

The application implements the complete UI/UX specification:
- **Canvas background**: `#F7F9FC`
- **Card / Input surfaces**: `#FFFFFF` with 16px radius and 1px `#E2E8F0` border
- **Primary Accent**: `#1D61E7` (Cobalt Blue)
- **Soft Icon Backgrounds**: `#EEF4FF` (12px radius, 44–48px size)
- **Secondary Pills**: `#EBF1FA`
- **Primary Text**: `#0F172A` (Slate 900)
- **Secondary Text**: `#64748B` (Slate 500)
- **Destructive Alerts**: `#DC2626` / `#FEF2F2`
- **Routing**: Implemented with `go_router` featuring Screen 1 Role Selection (`/`), Visitor Navigation Shell (`/explore`, `/search`, `/navigate-tab`), and authenticated Admin paths (`/admin-login`, `/admin-dashboard`, `/admin/sections`, `/admin/locations`, `/admin/route-studio`).

---

## ⚙️ Running the Project

```bash
cd campus_navigator
flutter pub get
flutter test
flutter run
```

---

## 🔒 Firebase Security & Configuration Status

- **Firebase Project Name**: Campus Navigator
- **Firebase Project ID**: `campus-navigator-application`
- **Configuration File**: [`lib/firebase_options.dart`](file:///d:/VISIOSPARK%20MOBILE%20APP%20COMPETITION/campus_navigator/lib/firebase_options.dart) (Generated via `flutterfire configure`)
- **Android App ID**: `1:374798080745:android:5af9368907a368a1c06e78`
- **Cloud Firestore Security Rules**: Fully deployed to project `campus-navigator-application`. Public read access for campus visitors; authenticated Admin UID required for create, update, and delete operations on `sections` and `locations`.
- **Firebase Authentication**: Integrated with email & password auth for administrator role authorization.

