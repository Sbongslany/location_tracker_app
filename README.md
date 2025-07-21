
Location Tracking App - Frontend
This is the Flutter frontend for a location tracking app that sends location data to a FastAPI backend via REST (POST /location, GET /locations) and WebSocket (/ws). Follow these step-by-step terminal instructions to set up, configure, and run the app, including how to determine the backend IP address or hostname (<your-backend-ip>).
Prerequisites

Flutter 3.32.7: Install from flutter.dev.
Dart: Included with Flutter.
curl: For testing backend authentication (optional).
A running FastAPI backend at https://<your-backend-ip>:8000.

Step-by-Step Setup and Running

Navigate to the frontend directory:Move to the Flutter project directory:
cd frontend


Install Flutter dependencies:Install the required packages:
flutter pub run build_runner build --delete-conflicting-outputs


Determine the backend IP or hostname (<your-backend-ip>):The backend IP or hostname is the address of your FastAPI server. Use one of these methods to find it:

Local backend (on your computer):
On Linux/Mac:ifconfig | grep inet

Look for an IP like 192.168.x.x (e.g., 192.168.1.100) under your network interface (e.g., en0, eth0).
On Windows:ipconfig

Find the IPv4 Address under your active network (e.g., 192.168.1.100).


Remote backend (on a server):
Use the server’s public IP (e.g., 203.0.113.10) , provided by your hosting service.

Verify backend is running:Test connectivity to the backend:curl https://<your-backend-ip>:8000

Replace <your-backend-ip> with the IP or hostname (e.g., 192.168.1.100). A response like {"detail":"Not Found"} confirms the backend is accessible.


Configure the backend URL:Edit AppConstants.baseUrl in lib/core/constants/app_constants.dart to match your backend:
static const String baseUrl = 'https://<your-backend-ip>:8000';

Replace <your-backend-ip> with the actual IP or hostname (e.g., https://192.168.1.100:8000 or https://example.com:8000). Save the file.

Authenticate with the backend (optional):Obtain a JWT token to verify backend authentication:
curl -X POST https://<your-backend-ip>:8000/auth/login \
-H "Content-Type: application/json" \
-d '{"email": "money@gmail.com", "password": "your-password"}'

Expected response:
{"access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...", "token_type": "bearer"}

The app handles authentication internally, but this step confirms the backend is set up correctly.

Run the Flutter app:Start the app on a connected device or emulator:
flutter run


If no device is connected, set up an emulator:flutter emulators
flutter emulators --launch <emulator-id>


Select the target device when prompted (e.g., emulator, physical device).



Troubleshooting

Connection Issues:
Ensure the backend is running at https://<your-backend-ip>:8000.
Verify AppConstants.baseUrl uses the correct IP or hostname (e.g., 192.168.1.100 or example.com).
Test backend connectivity:curl https://<your-backend-ip>:8000


Ensure HTTPS (http://) is used to avoid connection errors.


DioException Errors:
Check Flutter logs for errors:flutter run -v

Look for DioException: ... to identify network or API issues.


Backend Not Reachable:
Confirm the backend IP is correct.
Ensure the backend server is running on port 8000.



Notes

Always replace <your-backend-ip> with your backend’s actual IP address (e.g., 192.168.1.100) or hostname (e.g., example.com) in AppConstants.baseUrl and commands.
The app sends JSON payloads with user_id (e.g., {"user_id": 7, "latitude": -26.2693477, ...}), which the backend expects.
If issues persist, share:
Flutter logs (flutter run -v).
Output of curl https://<your-backend-ip>:8000.
The baseUrl set in AppConstants.baseUrl.


# location_tracker_app
# location_tracker_app
