# Smart Study Planner & Exam Preparation Tracker 📚

A **Flutter** mobile application for organizing study schedules, tracking topic progress, and getting smart study suggestions — all offline!

---

## 📱 Features

| Feature | Description |
|---|---|
| **Dashboard** | Overview of all subjects, topics, progress charts, and motivational quotes |
| **Subject & Topic Management** | Add, edit, delete subjects and topics with completion tracking |
| **Study Scheduling** | Plan study sessions with date, time, and duration |
| **Progress Tracking** | Mark topics as Not Started / In Progress / Completed |
| **Search & Filter** | Search topics by name, filter by subject and status |
| **Smart Suggestions** | Highlights the subject needing the most attention |
| **Offline First** | All data stored locally via Hive — works without internet |

---

## 🏗️ Architecture

```
lib/
├── models/
│   ├── subject_model.dart         # Subject data model
│   ├── subject_model.g.dart       # Hive adapter (generated)
│   ├── topic_model.dart           # Topic data model + TopicStatus enum
│   ├── topic_model.g.dart         # Hive adapter (generated)
│   ├── schedule_model.dart        # Schedule/session data model
│   └── schedule_model.g.dart      # Hive adapter (generated)
├── providers/
│   ├── subject_provider.dart      # Subject & topic state management
│   └── schedule_provider.dart     # Schedule state management
├── screens/
│   ├── dashboard_screen.dart      # Main dashboard with stats & charts
│   ├── subject_screen.dart        # Subject & topic management
│   ├── schedule_screen.dart       # Study session scheduling
│   ├── progress_screen.dart       # Progress tracking
│   └── search_screen.dart         # Search & filter
├── services/
│   ├── hive_service.dart          # Hive CRUD operations
│   └── app_theme.dart             # App theme, colors, typography
├── widgets/
│   └── common_widgets.dart        # Reusable widget components
└── main.dart                      # App entry point, routing, providers
```

---

## 🛠️ Tech Stack

- **Flutter** — UI framework
- **Provider** — State management
- **Hive + hive_flutter** — Offline local storage (NoSQL key-value)
- **fl_chart** — Pie chart for topic status visualization
- **Google Fonts (Poppins)** — Modern typography
- **intl** — Date formatting
- **uuid** — Unique ID generation

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.0.0
- Dart >= 3.0.0

### Installation

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/smart-study-planner.git
cd smart-study-planner

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 📊 Progress Formula

```
Completion % = (Completed Topics / Total Topics) × 100
```

Subject with the lowest completion % is highlighted as the **Smart Study Suggestion**.

---

## 🎨 UI Design

- **Color Palette**: Indigo primary (#6C63FF), Teal secondary (#43AA8B)
- **Typography**: Poppins (Google Fonts)
- **Design Style**: Clean card-based layout with subtle gradients
- **Navigation**: 5-tab bottom navigation bar
- **Animations**: Smooth animated status transitions

---

## 📝 Suggested Git Commits

```bash
git init
git add .
git commit -m "feat: initial Flutter project setup with dependencies"

git add lib/models/
git commit -m "feat: add Hive data models for Subject, Topic, and Schedule"

git add lib/services/ lib/providers/
git commit -m "feat: implement HiveService CRUD and Provider state management"

git add lib/screens/ lib/widgets/ lib/main.dart
git commit -m "feat: implement all 5 screens with navigation and UI"

git add README.md
git commit -m "docs: add README with architecture and setup guide"
```

---

## 🔄 App Flow

```
App Launch
    │
    ▼
HiveService.init() — Opens local database boxes
    │
    ▼
MultiProvider Setup — SubjectProvider + ScheduleProvider load data
    │
    ▼
MainNavigation (Bottom Nav Bar)
    ├── Dashboard     — Stats, charts, suggestion, today's sessions
    ├── Subjects      — Add/edit/delete subjects & topics
    ├── Schedule      — Plan study sessions
    ├── Progress      — Mark topic statuses, view progress
    └── Search        — Search & filter topics
```

---

## 📦 Data Storage

All data is stored locally using **Hive** (a fast NoSQL database for Flutter):

| Box | Model | TypeId |
|-----|-------|--------|
| `subjects` | SubjectModel | 0 |
| `topics` | TopicModel | 2 |
| `schedules` | ScheduleModel | 3 |

---

## 🎯 Smart Suggestion Logic

1. Calculate completion % for each subject
2. Find the subject with the **lowest** completion %
3. Within that subject, suggest the first **not-completed** topic
4. Display as a recommendation card on the Dashboard

---

## 👨‍💻 Developer Notes

- **Beginner Friendly**: Clean, well-commented code with simple architecture
- **No Firebase Required**: Fully offline — no backend dependencies
- **Modular**: Each screen is independent; easy to extend
- **Validation**: All forms have field validation with Snackbar feedback
- **Delete Protection**: All delete actions require confirmation dialog

---

*Built with ❤️ using Flutter*
