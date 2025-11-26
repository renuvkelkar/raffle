# Raffle App

A Flutter application for spinning a raffle wheel to randomly select items.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase Hosting Deployment

This app is configured to be deployed to Firebase Hosting.

### Prerequisites

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Create a Firebase project (if you haven't already):
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Click "Add project" and follow the instructions
   - Enable Firebase Hosting in your project

### Setup

1. **Select or Create a Firebase Project:**
   
   To see your available projects:
   ```bash
   firebase projects:list
   ```
   
   To use an existing project:
   ```bash
   firebase use <project-id>
   ```
   
   Example:
   ```bash
   firebase use aahaarchart
   ```
   
   Or create a new project:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Click "Add project" and follow the instructions
   - Then use: `firebase use <your-new-project-id>`

2. **Initialize Firebase Hosting:**
   ```bash
   firebase init hosting
   ```
   
   When prompted:
   - **Select a Firebase project**: Choose from the list or create a new one
   - **What do you want to use as your public directory?**: Enter `build/web`
   - **Configure as a single-page app**: Yes
   - **Set up automatic builds and deploys with GitHub?**: No (we'll deploy manually)
   - **File build/web/index.html already exists. Overwrite?**: No

### Build and Deploy

1. Build the Flutter web app:
   ```bash
   flutter build web --release
   ```

2. Deploy to Firebase Hosting:
   ```bash
   firebase deploy --only hosting
   ```

Your app will be live at: `https://your-project-id.web.app`

### Quick Deploy Script

You can also create a simple deploy script:

```bash
flutter build web --release && firebase deploy --only hosting
```

## Development

Run the app locally:
```bash
flutter run -d chrome
```
