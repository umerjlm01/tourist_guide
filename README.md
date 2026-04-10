# Tourist Guide Application

## 📖 Project Overview
The Tourist Guide App is a production-ready mobile application built entirely in Flutter. Designed to provide users with a seamless and intuitive travel planning experience, the app allows users to explore searchable tourist destinations, view detailed location information, interact with integrated maps, and manage their favorite spots. It is built focusing on optimal performance, modern UI/UX with Material 3, and graceful offline handling.

What sets this project apart is its strict adherence to **Clean Architecture** principles and robust reactive state management, making the codebase highly scalable, maintainable, and thoroughly testable.

## ✨ Key Features
* **User Authentication**: Secure dummy authentication flow handling user sessions.
* **Explore Destinations**: Browse a curated list of popular tourist spots with rich imagery and concise details.
* **Smart Search**: Quickly find specific destinations using an optimized search interface.
* **Interactive Maps**: Fully integrated Google Maps to visualize destination locations with custom markers (`google_maps_flutter`).
* **Favorites System**: Users can bookmark their favorite destinations for quick access later.
* **Offline Support**: Robust offline data caching to ensure users can still browse destinations without an active internet connection.
* **Modern UI & UX**: Beautiful, responsive layout following Material 3 design guidelines, complete with skeleton loading states (`shimmer`) and smooth transitions.

## 🏗️ Architecture & Tech Stack

This project implements **Clean Architecture** dividing the application into three decoupled layers: **Presentation**, **Domain**, and **Data**.

### Core Technologies
* **Framework**: Flutter (Dart)
* **State Management**: BLoC pattern combined with RxDart (`flutter_bloc`, `rxdart`) for performant and deeply reactive state streams.
* **Dependency Injection**: `get_it` for decoupling components and managing service locators.
* **Routing**: Declarative and deep-linkable routing using `go_router`.
* **Network & API**: HTTP networking handled robustly by `dio`.
* **Local Storage**: High-performance NoSQL database for offline caching using `hive` and `shared_preferences`.
* **Functional Error Handling**: Leveraging the `dartz` package for functional paradigms (like `Either<Failure, Success>`) to ensure type-safe exception handling across layers.
* **Asset Optimization**: `cached_network_image` for seamless image rendering and memory management.
