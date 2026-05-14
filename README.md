# Movie App

A simple Flutter movie application that uses the OMDb API to search movies, display movie lists, and show detailed movie information.

## Repository

GitHub Repository: https://github.com/zwesandarhtet4126-dot/movie_app.git

## Features

- Search movies using the OMDb API
- Movie list screen
- Movie detail screen
- Loading and error handling
- Clean folder structure
- Provider state management
- Responsive UI
- API integration using Dio
- Dark mode support
- Local caching using shared_preferences
- Pagination
- Unit and widget testing
- Basic animations

## API Used

OMDb API: https://www.omdbapi.com/

## Technologies Used

- Flutter
- Dart
- Provider
- Dio
- cached_network_image
- shared_preferences

## Project Structure

```text
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── navigation/
│   ├── responsive/
│   ├── routes/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   └── services/
├── providers/
├── screens/
├── widgets/
└── main.dart
```

## Setup Instructions

### 1. Clone the repository

```bash
git clone https://github.com/zwesandarhtet4126-dot/movie_app.git
```

### 2. Go to the project folder

```bash
cd movie_app
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the app

```bash
flutter run
```

## Run Tests

To run the unit and widget tests:

```bash
flutter test
```

## Build APK

To build the release APK:

```bash
flutter build apk --release
```

The APK file will be generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

You can rename the generated APK file to:

```text
movie_app.apk
```

## Submission Files

For submission, provide:

1. GitHub repository link: https://github.com/zwesandarhtet4126-dot/movie_app.git
2. APK file: `movie_app.apk`
3. README file with setup instructions

## Notes

This app uses the OMDb API to search and display movie information. The project also includes bonus features such as dark mode support, local caching, pagination, unit/widget testing, and basic animations.
