# Health and Wellness Tracker

A student wellness app built with Expo and React Native. The app connects to a PHP API running on XAMPP, with MySQL/MariaDB for data storage. It supports Android, iOS, and web through Expo.

## Features

- Student registration and sign-in; passwords are hashed by the PHP API.
- Personal wellness dashboard and check-ins for mood, fitness, sleep, nutrition, and stress.
- Wellness trends, summaries, and threshold-based alerts.
- Counsellor directory and support contacts.
- Optional student consent for data sharing.
- Staff access to consented student summaries and alert acknowledgement.
- SecureStore for native session tokens; browser local storage on web.

## Technology

- Expo and React Native
- Expo Router and TypeScript
- PHP 8.1+ API with PDO
- MySQL/MariaDB through XAMPP
- Expo SecureStore for native token storage

## Project structure

```text
Health and Wellness Tracker/
├── api/
│   └── index.php            # PHP API
├── database/
│   ├── schema.sql           # Database schema export
│   └── seed.sql             # Wellness indicator seed data
├── src/
│   ├── app/                  # Expo Router screens
│   ├── components/           # Shared UI components
│   ├── context/              # Authentication state
│   └── services/             # API client and data models
├── assets/                   # App images and icons
├── .env.example              # Example API URL setting
├── app.json                  # Expo app configuration
├── package.json              # Dependencies and commands
└── README.md

Requirements
Node.js and npm
XAMPP with Apache and MySQL/MariaDB
PHP 8.1 or later with PDO MySQL and mbstring enabled
Expo Go on a physical device, or an Android emulator

Set up the PHP API
Place the project folder under XAMPP's htdocs directory. The API should be available at:
C:\xampp\htdocs\Health and Wellness Tracker\api\index.php
Start Apache and MySQL in the XAMPP Control Panel.

The API uses these default local database settings:
Host:     127.0.0.1
Port:     3306
Database: health_wellness_tracker_db
Username: root
Password: (empty)

API overview
API requests use this base URL:

Most authenticated requests require the bearer token returned by registration or sign-in:

Action	Method	Purpose
health	GET	Check the API and database connection
register	POST	Create a student account
login	POST	Sign in with a username or email
me	GET	Retrieve the signed-in account
dashboard	GET	Retrieve personal wellness dashboard data
indicators	GET	List active wellness indicators
entries	GET	Read wellness check-in entries
entries	POST	Save or update a wellness entry
alerts	GET	List the signed-in user's alerts
consent	PATCH	Update student data-sharing consent
counsellors	GET	List active counsellors and support contacts
consented-students	GET	Staff-only list of students who consented to sharing
student-summary	GET	Staff-only summary for a consented student
acknowledge	POST	Staff-only alert acknowledgement
