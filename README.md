# Nova Chat

A production-grade real-time chat application built with Flutter and Firebase, featuring Clean Architecture and BLoC state management.

## Architecture

This project is structured according to Clean Architecture principles to ensure decoupling of business logic, scalability, and maintainability:

* **Core**: Common themes, styles, configurations, and shared models.
* **Features**: Modular division of capabilities (Auth, Chat, Home, Profile, Splash). Each feature consists of:
  * **Data**: Data sources, repositories implementation, and models.
  * **Domain**: Entities, repository interfaces, and use cases.
  * **Presentation**: BLoC implementations (events, states) and user interface views.

## Key Features

* **Authentication**: Email/Password authentication.
* **Real-time Messaging**: Instant message delivery with text and image support.
* **Presence System**: Real-time online/offline user status updates.
* **Typing Indicators**: Live typing state feedback.
* **Read Receipts**: Message delivery and read confirmation statuses.
* **Local Notifications**: Real-time message banners handled via local Firestore listeners.
* **Theme Management**: Dark and light themes supported globally.

## Technology Stack

* **State Management**: flutter_bloc
* **Dependency Injection**: get_it
* **Backend Services**: Firebase Authentication, Cloud Firestore, Firebase Storage
* **Local Notifications**: flutter_local_notifications

## Setup and Installation

1. Ensure the Flutter SDK is installed.
2. Clone the repository.
3. Configure Firebase by adding the platform-specific configuration files (`google-services.json` for Android and `GoogleService-Info.plist` for iOS).
4. Run `flutter pub get` to fetch dependencies.
5. Launch the application using `flutter run`.
