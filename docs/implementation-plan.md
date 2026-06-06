# Flutter Hostel Attendance App Implementation Plan

## Product Summary
- Build a minimal Flutter-based hostel attendance app.
- Store all app data locally for offline-first usage.
- Model the hostel around rooms, students, room assignments, and daily attendance.
- Keep the UI clean, grayscale, card-based, and intentionally simple.

## Tech Stack
- Flutter for the frontend
- Local database layer with SQLite
- Storage abstraction to support Android, iOS, and Web from one app codebase
- Simple MVC-ish structure for readability and easier onboarding
- Optional supporting packages when implementation starts:
  - `go_router` for navigation
  - `drift` for typed database access
  - `sqlite3_flutter_libs` for mobile SQLite support
  - `intl` for date formatting

## Folder Structure
```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
  core/
    utils/
    widgets/
  data/
    db/
    repositories/
  features/
    dashboard/
      views/
    rooms/
      models/
      controllers/
      views/
    students/
      models/
      controllers/
      views/
    attendance/
      models/
      controllers/
      views/
test/
```

## Data Entities
### Rooms
- `id`
- `name`
- `floor` optional
- `capacity` optional
- `createdAt`

### Students
- `id`
- `name`
- `registrationNo`
- `phone` optional
- `isActive`
- `createdAt`

### Room Assignments
- `id`
- `studentId`
- `roomId`
- `startDate`
- `endDate` optional

### Attendance Records
- `id`
- `studentId`
- `roomId`
- `date`
- `status`
- `markedAt`
- `note` optional

## Core App Flows
- Create and manage hostel rooms
- Create and manage student records
- Assign students to rooms
- Take daily attendance by room
- View today’s attendance summary on the dashboard
- Review attendance history and simple reports with filters

## Theme Direction
- Minimalistic interface only
- Gray monotone palette
- No bright colors
- No gradients
- No glassmorphism
- Use cards for grouped content
- Prefer soft borders, rounded corners, and strong spacing over visual effects

## Test Approach
- Unit tests for helpers such as date handling and attendance state mapping
- Repository tests for local data operations
- Widget tests for core screens and attendance flows
- Manual testing across Android, iOS, and Web for local persistence behavior

## Assumptions
- Single-hostel support only in v1
- No authentication in v1
- No cloud sync in v1
- Reports mean in-app filtered views, not exports yet
- Web support requires a storage abstraction because SQLite setup differs by platform
