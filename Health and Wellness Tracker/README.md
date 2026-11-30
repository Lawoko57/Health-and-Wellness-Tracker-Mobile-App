# Health and Wellness Tracker

A student wellness app built with Expo / React Native and a PHP API backed by the XAMPP MySQL database `health_wellness_tracker_db`.

## Features

- Student registration and sign-in, with passwords hashed by PHP.
- A personal dashboard, daily mood, fitness, sleep, nutrition, and stress check-ins, and weekly patterns.
- Daily values, monthly summaries, privacy consent, and threshold alerts saved to MySQL.
- Counsellor directory and consent-gated staff summaries. Staff accounts must be linked to an active row in `counsellors`; administrators can also view consented summaries.
- Expo SecureStore for native session tokens. Web uses browser local storage.

## Start the XAMPP API

1. In the XAMPP Control Panel, start **Apache** and **MySQL**.
2. The API is already located under XAMPP's `htdocs` document root:

   ```text
   C:\xampp\htdocs\Health and Wellness Tracker\api\index.php
   ```

3. Confirm the API can reach MySQL:

   ```text
   http://localhost/Health%20and%20Wellness%20Tracker/api/index.php?action=health
   ```

   A working response is `{"ok":true,...,"database":"connected"}`.

The current XAMPP installation already has the 20-table database and wellness indicator records. The app connects to that existing schema without dropping or replacing data. `database\schema.sql` is a schema-only export for a fresh local database; it contains no user or wellness records. `database\seed.sql` adds the six standard check-in measures if they are missing. Do not import the schema dump over a database containing data.

The PHP API defaults to XAMPP's local MySQL settings (`127.0.0.1`, database `health_wellness_tracker_db`, user `root`, empty password). Override them with Apache environment variables `HWT_DB_HOST`, `HWT_DB_PORT`, `HWT_DB_NAME`, `HWT_DB_USER`, and `HWT_DB_PASSWORD` if your XAMPP credentials differ. Do not expose MySQL credentials in the Expo app.

This configuration is for local development only. Do not expose the default XAMPP account or plain-HTTP API to the public internet; production deployments need a restricted MySQL account, HTTPS, and an origin allowlist.

## Run with Expo Go

Install JavaScript dependencies and start Metro:

```powershell
npm.cmd install
npx.cmd expo start
```

Scan the QR code with Expo Go. Android emulators use `10.0.2.2` for the host computer; physical devices use the computer address reported by Expo. The app infers the development host where possible.

If your phone cannot reach the API automatically, create `.env.local` in the project root and set the computer's current LAN IPv4 address:

```dotenv
EXPO_PUBLIC_API_URL=http://YOUR_COMPUTER_IP/Health%20and%20Wellness%20Tracker/api/index.php
```

Keep the phone and computer on the same network and allow Apache through Windows Firewall. `.env.local` is ignored by Git. Restart Expo after changing it.

## API actions

All actions use `api\index.php?action=...`. Authenticated actions take a bearer token.

| Action | Method | Purpose |
| --- | --- | --- |
| `health` | GET | Check the API and database connection |
| `register`, `login` | POST | Create a student account or sign in |
| `me` | GET | Restore the signed-in account |
| `dashboard`, `indicators`, `entries`, `alerts` | GET | Read personal wellness data |
| `entries` | POST | Save or update one measure for a day |
| `consent` | PATCH | Update counsellor-sharing consent |
| `counsellors` | GET | Read active support contacts |
| `consented-students`, `student-summary` | GET | Staff-only, consent-gated summaries |
| `acknowledge` | POST | Staff-only alert acknowledgement |

## Validation

```powershell
npx.cmd tsc --noEmit
npx.cmd eslint src
php.exe -l api\index.php
```
