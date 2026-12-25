# Driver Booking and Live Tracking

This is an Android app for booking a driver and following the trip on a map. Guests can book without creating an account. Drivers sign in with their phone number and an OTP to see their assigned trips.

Both roles use the same Flutter app. The API runs separately using FastAPI and stores bookings, drivers and location updates in Cloud Firestore.

[Flutter app](https://github.com/Gourav0967/driver_booking_app) · [FastAPI backend](https://github.com/Gourav0967/driver_booking_app_backend)

## Local setup

I had limited time to complete the assignment, so I haven’t deployed the backend to a public server. To try the app, run the FastAPI backend on your computer and keep it running during the demo. You’ll need an internet connection for Firestore and Google Maps.

Clone both projects into the same parent folder. Skip any repository you already have.

```sh
git clone https://github.com/Gourav0967/driver_booking_app.git
git clone https://github.com/Gourav0967/driver_booking_app_backend.git
```

Open one terminal in `driver_booking_app_backend` for the API and another in `driver_booking_app` for Flutter.

### 1. Start the backend

Start in the **backend folder**, where you'll find `requirements.txt`, `app/` and `scripts/`. The commands below are for macOS or Linux. I used Python 3.14.

```sh
python3 -m venv venv
source venv/bin/activate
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

### 2. Set up the Flutter app

Open a second terminal in the **Flutter folder**, where you'll find `pubspec.yaml`. I used Flutter 3.50.4 with Dart 3.14.4.

1. Enable Maps SDK for Android, Places API (New) and Geocoding API in your Google Cloud project.
2. In `android/app/src/main/AndroidManifest.xml`, replace the value of `com.google.android.geo.API_KEY` with your Android Maps key.
3. Run `flutter pub get` in the Flutter folder. Replace `YOUR_PICKER_KEY` in the commands below with your location picker API key.

### 3. Choose how to run the app

#### Android emulator

Start an emulator with Google Play services and run the following command in the Flutter terminal.

```sh
flutter run --dart-define=MAPS_API_KEY=YOUR_PICKER_KEY
```

The default API address, `http://10.0.2.2:8000`, points to the computer running the Android emulator.

#### Physical Android phone over Wi-Fi

1. Connect the phone and computer to the same trusted Wi-Fi network.
2. In the backend terminal, stop the server with Ctrl+C and restart it with the command below so the phone can reach it.

   ```sh
   python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
   ```

3. Find your computer’s Wi-Fi IP address. On macOS, check **System Settings → Wi-Fi → Details → TCP/IP**. On Linux, run `hostname -I` and use the Wi-Fi address.
4. Open `http://192.168.1.20:8000/health` in the phone’s browser, replacing `192.168.1.20` with your computer’s IP. You should see `{"status":"Healthy"}`. If it doesn’t load, check that the firewall allows connections to port 8000 from your local network.
5. In the Flutter terminal, build the APK with the same IP address.

   ```sh
   flutter build apk --release \
     --dart-define=API_BASE_URL=http://192.168.1.20:8000 \
     --dart-define=MAPS_API_KEY=YOUR_PICKER_KEY
   ```

6. Copy `build/app/outputs/flutter-apk/app-release.apk` to the phone and install it. Keep the computer awake and the backend running.

The API address is saved in the APK when you build it. If you’re using a different computer or the Wi-Fi IP changes, rebuild and reinstall the APK with the new address.

## Try a trip

Use two phones or emulators so you can watch the guest map while updating the trip as the driver.

| Demo driver | Phone | Vehicle |
| --- | --- | --- |
| Rahul Sharma | `+919000000001` | MH12AB1234 |
| Amit Patil | `+919000000002` | MH12CD5678 |

1. On the first device, choose **Continue as Guest**. Enter your name and phone number, pick both locations and choose a pickup time.
2. Confirm the booking. The app shows the booking reference, tracking token and assigned driver. Tap **Track my driver** on the confirmation screen. Keep the map open while you try the driver steps. To look up a different booking from this screen, tap **Change token**, paste the other booking’s token and tap **Track my driver**.
3. On the second device, choose **Continue as Driver**. Use the assigned driver's number, including `+91`, and request an OTP. The demo backend uses `123456` and prints it in the server terminal. It doesn't send an SMS.
4. Open the assigned trip, tap **Start journey to pickup** and allow location access. On an emulator, change the GPS position under **Extended controls → Location** to simulate movement.
5. Watch the guest map. The driver app sends a location about every 10 seconds. The guest app checks for updates every 7 seconds, so the marker may take a few seconds to move.
6. Tap **Navigate to pickup** under the map to open Google Maps directions. Return to the driver app and tap **Mark arrived at pickup**. The navigation button now reads **Navigate to drop**.
7. After arrival, start the trip and complete it. Check that the guest sees **Completed** and the driver stops sharing their location.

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

## Tests

Run all Flutter tests from the Flutter folder.

```sh
flutter test
```

The 13 tests cover booking validation, API field mapping, trip status changes, Google Maps destinations and guest tracking. The tracking tests simulate missing GPS data and network errors, and check that polling stops when the trip ends. Use the two-device walkthrough above to check the live API and map.

## Known limitations

- Guest tracking opens from the booking confirmation. There’s no shortcut on the home screen to enter a saved token after restarting the app.
- Keep the driver app open during the demo. GPS sharing may pause in the background and doesn't automatically resume after an app restart.
- The fixed OTP is for local testing only.
- Backend tests are pending.
