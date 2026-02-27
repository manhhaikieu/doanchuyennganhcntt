Smart Travel App — Server

This is a minimal Express server that uses the Firebase Admin SDK to read/write Firestore.

Setup (local):

1. Create a Firebase service account and download the JSON key.
2. Set the environment variable `GOOGLE_APPLICATION_CREDENTIALS` to the path of that JSON file.
3. From this folder run:

```
npm install
npm run dev
```

Endpoints:

- GET /health — health check
- GET /places — list places from Firestore
- POST /places — add a place (JSON payload)
- GET /seed — seed sample places (convenience only)

Proxy endpoints for LocationIQ (optional):

- GET /proxy/location/search?q={query}&limit={n} — forward geocoding (returns LocationIQ results)
- GET /proxy/location/autocomplete?q={query}&limit={n} — autocomplete suggestions
- GET /proxy/location/reverse?lat={lat}&lon={lon} — reverse geocoding

To enable the proxy, set the environment variable `LOCATIONIQ_API_KEY` (the server will forward requests to LocationIQ using that key).

Note: In production, secure these proxy endpoints (rate-limit, auth) to avoid abuse.
