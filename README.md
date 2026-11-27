# CampusFix

A Flutter campus facility reporting app. It works fully offline: accounts and
reports are saved on the phone with `shared_preferences` (no Firebase, no internet needed).

## Features
- Sign up / log in with Student or Staff role
- Student: report an issue (category, location, description, camera photo)
- Student: track reports (Pending, In Progress, Resolved) with search
- Staff: dashboard with status counts, filters, technician assignment, status updates

## Demo accounts (created on first launch)
- Student: student@campus.edu / student123
- Staff:   staff@campus.edu / staff1234

## Run
    flutter pub get
    flutter run

## Build the APK
    flutter build apk --release
    # build/app/outputs/flutter-apk/app-release.apk
