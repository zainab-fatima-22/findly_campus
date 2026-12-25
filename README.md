# Findly Campus

Lost and found app for university students (Flutter + Firebase).

## Run

    flutter create . --platforms=android
    flutter pub get
    flutter run
    flutter build apk

Without Firebase it runs in offline demo mode (data resets on restart):
demo@cust.pk or admin@cust.pk, password 123456.

## Connect Firebase

1. Create a project at console.firebase.google.com and add an Android app
   (package name: com.example.findly_campus).
2. Authentication > Sign-in method: enable Email/Password.
3. Firestore Database: create it, then paste firestore.rules into Rules and publish.
4. Project settings: copy API key, App ID, sender ID and project ID into lib/config.dart.
5. Run the app and register admin@cust.pk first. That account can delete any report.

Photos are stored compressed inside Firestore, so Cloud Storage is not needed.

Developed by Sana Fatima

today i am heretoday i am heretoday i am here
