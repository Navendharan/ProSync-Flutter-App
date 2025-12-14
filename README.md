ProSync: Collaborative Productivity Ecosystem

ProSync is a cross-platform mobile application designed to merge personal task management with team collaboration and gamified self-improvement. Unlike standard to-do lists, ProSync integrates "Squads" (teams), real-time chat, and an XP-based progression system to keep users engaged and productive.

📱 Key Features

1. Task Management ("Quests")

Dual-View System: Switch seamlessly between Daily Tasks and Long-Term Goals using a custom 3D page-flip animation.

Hierarchical Goals: Break down large projects into Chapters, Topics, and Units for granular tracking.

Interactive UI: Drag-and-drop reordering, swipe-to-complete, and animated progress rings.

2. Team Collaboration ("Squads")

Squad Hub: A dedicated space for teams to share quests and track collective progress.

Real-Time Chat: Integrated chat feature with emoji reactions, replies, and read receipts (powered by Firestore).

Shared Quests: Assign tasks to the entire squad and monitor completion rates in real-time.

3. Gamification & Wellness

XP System: Earn Experience Points (XP) for completing tasks to level up and maintain daily streaks.

Mood Tracking: Log daily moods and correlate them with productivity levels using visual stats.

Pomodoro Timer: Built-in focus timer with customizable work/break intervals.

🛠️ Tech Stack

Framework: Flutter (Dart)

Backend: Firebase (Authentication, Firestore Database)

State Management: Provider

Reactive Programming: RxDart (for combining personal & squad data streams)

Key Packages:

firebase_auth & cloud_firestore

table_calendar

page_flip_builder

google_fonts

🚀 Getting Started

To test or view this project:

Download: Download the source code (or the repository ZIP) and extract it to your computer.

Open Project: Open the folder in your preferred IDE (VS Code or Android Studio).

Install Dependencies:

Open the terminal in the IDE and run: flutter pub get

Firebase Setup:

Ensure google-services.json (Android) and GoogleService-Info.plist (iOS) are present in the respective app folders.

Run:

Select your emulator/device and click "Run" (or type flutter run in the terminal).

🔮 Future Roadmap

Quest Templates: Pre-built task lists for common projects.

Push Notifications: Reminders for due dates and squad mentions.

Cross-Platform: Expansion to Web and Desktop targets.

Developed by: Navendharan G & Team