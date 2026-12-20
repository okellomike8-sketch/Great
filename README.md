# my_mobile_app

A Flutter mobile application with a Firebase backend (database and authentication).

> Replace this paragraph with 2-3 sentences describing what the app does and who it is for.

## Team and Branches

Repository: https://github.com/okellomike8-sketch/Great

| Branch | Owner / Purpose |
|---|---|
| `main` | Stable code. Only merge finished, working features. |
| `napolu-flutter-lead` | Napolu - Flutter development |
| `salmah-analysis` | Salmah - analysis work |

Each team member works only in their own branch, then opens a Pull Request into `main`.

## Project Structure

```
my_mobile_app/
├── lib/              # Dart source code (screens, pages, logic)
│   ├── main.dart     # App entry point
│   ├── canteen_catalog.dart
│   └── financial_pages.dart
├── android/          # Android files
├── web/              # Web (Chrome / Edge) files
├── docs/             # Documentation
├── firebase.json     # Firebase configuration
└── pubspec.yaml      # Packages and assets
```

## 1. Requirements

Install these once on your computer:

- [Git](https://git-scm.com/downloads)
- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows)
- [Visual Studio Code](https://code.visualstudio.com/) with the **Flutter** and **Dart** extensions
- [Android Studio](https://developer.android.com/studio) (for the Android SDK and the emulator)
- [Node.js](https://nodejs.org/) (needed for the Firebase tools)

Check that everything is installed correctly:

```
flutter doctor
```

Fix anything marked with a red X before continuing.

## 2. Get the Code

```
git clone https://github.com/okellomike8-sketch/Great.git
cd Great
```

Switch to your own branch:

```
git checkout napolu-flutter-lead
```

(or `git checkout salmah-analysis`)

Install the project packages:

```
flutter pub get
```

## 3. Database Setup (Firebase)

The database is hosted online by Firebase, so there is no local database server to start. Each person only needs to connect the app to the Firebase project.

**Step 1 - Get access.** The project owner must add your Google account to the Firebase project (Firebase Console > Project settings > Users and permissions).

**Step 2 - Install the Firebase tools:**

```
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

**Step 3 - Sign in:**

```
firebase login
```

**Step 4 - Connect the app to the project:**

```
flutterfire configure
```

Choose the project, then select the platforms (Android, Web). This creates the file `lib/firebase_options.dart`.

**Step 5 - Check the database in the console.** Open https://console.firebase.google.com, choose the project, then go to **Build > Firestore Database** (or Realtime Database) to see the data.

### Optional: Run the database locally (emulator)

Use this to test without touching the real data:

```
firebase init emulators
firebase emulators:start
```

The emulator dashboard opens at http://localhost:4000.

## 4. Run the App (Front End)

### On Chrome (quickest way to test)

```
flutter run -d chrome
```

### On Edge

```
flutter run -d edge
```

### On Windows desktop

```
flutter run -d windows
```

To see all available devices:

```
flutter devices
```

While the app is running in the terminal:

| Key | Action |
|---|---|
| `r` | Hot reload (apply code changes quickly) |
| `R` | Hot restart |
| `q` | Quit |

## 5. Run the App on a Phone

### Option A - Android phone with a USB cable

1. On the phone, open **Settings > About phone** and tap **Build number** 7 times to enable Developer options.
2. Open **Settings > Developer options** and turn on **USB debugging**.
3. Connect the phone to the computer with a USB cable. Tap **Allow** on the phone when it asks to trust the computer.
4. Check that the phone is detected:

```
flutter devices
```

5. Run the app on the phone:

```
flutter run -d <device-id>
```

If only one phone is connected, `flutter run` is enough.

### Option B - Install the APK file (no cable)

Build the APK:

```
flutter build apk --release
```

The file is created at:

```
build\app\outputs\flutter-apk\app-release.apk
```

Send it to the phone (WhatsApp, Bluetooth, Google Drive or USB). Open it on the phone and tap **Install**. If asked, allow **Install from unknown sources**.

### Option C - Android emulator

1. Open Android Studio > **Device Manager** > **Create device**.
2. Start the emulator.
3. Run:

```
flutter run
```

## 6. Git Commands for the Team

Save your work and send it to GitHub:

```
git add .
git commit -m "Describe what you changed"
git push
```

Get the latest changes from `main` into your branch:

```
git checkout main
git pull
git checkout napolu-flutter-lead
git merge main
```

Create a new branch:

```
git checkout -b new-branch-name
git push -u origin new-branch-name
```

See which branch you are on:

```
git branch
```

## 7. Common Problems

| Problem | Fix |
|---|---|
| `flutter is not recognized` | Add the Flutter `bin` folder to the Windows PATH, then restart VS Code. |
| Phone not showing in `flutter devices` | Check the USB cable, turn USB debugging on, tap **Allow** on the phone. |
| Package errors | Run `flutter clean`, then `flutter pub get`. |
| Firebase errors on start | Run `flutterfire configure` again and make sure `lib/firebase_options.dart` exists. |
| `git push` rejected | Run `git pull` first, then push again. |
| Android licence errors | Run `flutter doctor --android-licenses` and accept all. |

## 8. Contributors

- okellomike8-sketch (owner)
- Napolu
- Salmah
