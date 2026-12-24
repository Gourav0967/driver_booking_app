# Driver Booking and Live Tracking

This is an Android app for booking a driver and following the trip on a map. Guests can book without creating an account. Drivers sign in with their phone number and an OTP to see their assigned trips.

Both roles use the same Flutter app. The API runs separately using FastAPI and stores bookings, drivers and location updates in Cloud Firestore.

## Run the backend

Start in the **backend folder**, where you'll find `requirements.txt`, `app/` and `scripts/`. The commands below are for macOS or Linux. I used Python 3.14.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Create a Firebase project and a Firestore database. Download a service account key from Firebase project settings and save it as `serviceAccountKey.json` in the backend folder. Keep this file and `.env` out of Git.

Create a file named `.env` next to `requirements.txt`.

```dotenv
FIREBASE_PROJECT_ID=your-firebase-project-id
GOOGLE_APPLICATION_CREDENTIALS=serviceAccountKey.json
JWT_SECRET_KEY=replace-with-a-random-secret
```

You can generate a value for `JWT_SECRET_KEY` with `openssl rand -hex 32`.

Run these commands to add the two demo drivers and start the API.

```sh
python -m scripts.seed_driver
python -m uvicorn app.main:app --reload --port 8000
```

The seed script skips existing drivers. Running it again won't free a driver who is already on a trip. Firestore creates the collections as the app writes data, so there's no separate migration step.

Open the [health check](http://localhost:8000/health) to confirm the server is running. You can also try the endpoints in [Swagger](http://localhost:8000/docs). Leave this terminal open to see the OTP when a driver signs in.

## Run the Android app

Open a second terminal in the **Flutter folder**, where you'll find `pubspec.yaml`. I used Flutter 3.50.4 with Dart 3.14.4.

1. Enable Maps SDK for Android, Places API (New) and Geocoding API in your Google Cloud project.
2. In `android/app/src/main/AndroidManifest.xml`, replace the value of `com.google.android.geo.API_KEY` with your Android Maps key.
3. Start an Android emulator with Google Play services. Pass the key for the location picker through `MAPS_API_KEY` when you run the app.

```sh
flutter pub get
flutter run --dart-define=MAPS_API_KEY=YOUR_PICKER_KEY
```

The app uses `http://10.0.2.2:8000` by default. This points to the computer running the Android emulator.

**Using a physical phone?** Connect the phone and computer to the same trusted Wi-Fi network. Restart the API with `python -m uvicorn app.main:app --host 0.0.0.0 --port 8000`. Replace the example IP below with your computer's local IP address.

```sh
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000 --dart-define=MAPS_API_KEY=YOUR_PICKER_KEY
```

## Try a trip

Use two phones or emulators so you can watch the guest map while updating the trip as the driver.

| Demo driver | Phone | Vehicle |
| --- | --- | --- |
| Rahul Sharma | `+919000000001` | MH12AB1234 |
| Amit Patil | `+919000000002` | MH12CD5678 |

1. On the first device, choose **Continue as Guest**. Enter your name and phone number, pick both locations and choose a pickup time.
2. Confirm the booking. The app shows the booking reference, tracking token and assigned driver. Tap **Track my driver**. To reopen the trip later, choose **Track a booking** on the home screen and paste the token.
3. On the second device, choose **Continue as Driver**. Use the assigned driver's number, including `+91`, and request an OTP. The demo backend uses `123456` and prints it in the server terminal. It doesn't send an SMS.
4. Open the assigned trip, tap **Start journey to pickup** and allow location access. On an emulator, change the GPS position under **Extended controls → Location** to simulate movement.
5. Watch the guest map. The driver app sends a location about every 10 seconds. The guest app checks for updates every 7 seconds, so the marker may take a few seconds to move.
6. Mark arrival, start the trip and complete it. Check that the guest sees **Completed** and the driver stops sharing their location.

## API

| Method | Path | Purpose |
| --- | --- | --- |
| POST | `/bookings` | Create a booking and assign an available driver |
| GET | `/track/{token}` | Get the trip status, driver details and latest location |
| POST | `/driver/otp/request` | Request a driver OTP |
| POST | `/driver/otp/verify` | Verify the OTP and get an access token |
| GET | `/driver/trips` | List the signed-in driver's trips |
| POST | `/driver/trips/{booking_id}/status` | Move a trip to the next step |
| POST | `/driver/trips/{booking_id}/location` | Save the driver's latest GPS position |

Driver trip requests use a bearer token. Guests only need the tracking token, so share it only with someone who should be able to see the trip.

## Tests and APK

Run the tracking tests from the Flutter folder.

```sh
flutter test test/tracking_test.dart
```

These tests cover invalid tokens, missing GPS data, network interruptions and stopping updates when a trip ends. They use simulated responses. Use the two-device walkthrough above to check the live API and map.

To build a release APK, replace the example URL with an API address the target phone can reach.

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://your-api.example.com --dart-define=MAPS_API_KEY=YOUR_PICKER_KEY
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Known limitations

- Keep the driver app open during the demo. GPS sharing may pause in the background and doesn't automatically resume after an app restart.
- The trip screen shows an embedded map. Opening directions in Google Maps is still pending.
- The fixed OTP is for local testing only.
- The original Flutter counter test still references `MyApp`, so the full test suite fails to compile. Backend tests are also pending.
