# 🎀 SECURE FASHION — LUNA
### ✧ Elegance is an art. Security is a priority. ✧

<div align="center">

<img src="https://img.shields.io/badge/FLUTTER-Dart-E8A0BF?style=for-the-badge&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/CYBERSECURITY-SECURED-C77D9A?style=for-the-badge&logo=shieldsdotio&logoColor=white" />
<img src="https://img.shields.io/badge/DATABASE-SQL-D9A0B5?style=for-the-badge&logo=mysql&logoColor=white" />
<img src="https://img.shields.io/badge/PROJECT-LUNA-F2C6D8?style=for-the-badge" />

<br/>

**A fashion shopping application where modern design meets application security.**

*Designed with elegance. Developed with care. Protected with purpose.*

<br/>

<a href="https://github.com/had200/secure_fashion_store">
<img src="https://img.shields.io/badge/VIEW%20SOURCE%20CODE-181717?style=for-the-badge&logo=github&logoColor=white" />
</a>

<a href="./LUNA-pink-showcase.html">
<img src="https://img.shields.io/badge/EXPLORE%20LUNA-DB8AA8?style=for-the-badge&logo=html5&logoColor=white" />
</a>

</div>

---

## ♡ 01. ABOUT LUNA

**SECURE FASHION — LUNA** is a Flutter-based fashion shopping application developed as part of a practical application security project.

The application provides a digital shopping experience with user registration, authentication, product browsing, product details, shopping cart management and personalized settings.

Beyond its shopping functionalities, LUNA focuses on protecting user information, securing application sessions, protecting network communications and improving the privacy of sensitive information.

The project explores the integration of cybersecurity principles into a real-world mobile application through three main areas:

- **Backend Security:** Protecting authentication, database operations and API communications.
- **Mobile Application Security:** Protecting local information, user inputs, sessions and application displays.
- **Advanced Security:** Exploring secure web content, application hardening and additional authentication mechanisms.

> ✧ Our philosophy: A beautiful shopping experience should also be a secure one. ✧

---

## 🌸 02. APPLICATION FEATURES

| Feature | Description |
|:--|:--|
| ♡ User Authentication | Login and account registration |
| ♡ Product Catalog | Browse available fashion products |
| ♡ Product Details | Display individual product information |
| ♡ Shopping Cart | Add, manage and remove products |
| ♡ Price Management | Dedicated product price update interface |
| ♡ Notifications | Manage and display order notifications |
| ♡ Privacy Settings | Control the visibility of sensitive information |
| ♡ Storage Management | Save, modify and remove application preferences |
| ♡ Personalization | Language, color theme and dark mode |

---

## 🛡️ 03. SECURITY IMPLEMENTATION

The security architecture follows the three parts of the practical assignment.

### ✧ PART I — BACKEND & NETWORK SECURITY

**1. SQL Injection Protection**

Database operations must use parameterized queries and validated inputs instead of directly concatenating user-provided values into SQL statements.

The database layer must enforce safe query execution for authentication, product operations and user-related data.

**2. DoS & DDoS Protection**

The API security layer should control excessive requests and protect server resources through request validation, timeouts and rate limiting.

**3. Protected Authentication Sessions**

LUNA uses token-based authentication with JWT.

Implemented client-side mechanisms include:

- Secure token storage using Flutter Secure Storage.
- Session validation through the authentication API.
- Session invalidation when the server returns HTTP 401.
- Logout functionality with a server-side logout request.
- Request timeouts.

**4. HTTP Packet Sniffing Protection**

The application uses HTTPS endpoints and configures a certificate-aware HTTP client.

The API client loads a trusted certificate and configures a secure TLS connection for supported native platforms.

**5. Authorization & Access Control**

The application architecture should enforce role-based authorization on both the application and database/API sides.

Access to protected operations must be checked by the backend, not simply hidden in the Flutter interface.

---

### ✧ PART II — MOBILE APPLICATION SECURITY & PRIVACY

**1. Sensitive Information Visibility**

Sensitive information can be hidden or revealed through dedicated privacy controls.

Password fields use obscured input, and the login interface automatically hides a revealed password when the application loses focus.

**2. Secure Storage & Shared Preferences**

LUNA uses two storage mechanisms according to the type of information:

| Storage | Purpose |
|:--|:--|
| Flutter Secure Storage | Sensitive information, saved addresses, authentication tokens and private drafts |
| Shared Preferences | Language, theme color and dark mode |

Users can save, read, modify and delete stored preferences and information.

**3. Secure Keyboard Inputs**

The authentication interface applies input protection measures:

- Password obscuring.
- Disabled autocorrection.
- Disabled keyboard suggestions.
- Disabled personalized keyboard learning.
- Controlled form validation.
- Appropriate keyboard input actions.

**4. Screenshot & Insecure Display Protection**

The privacy interface includes Android `FLAG_SECURE` protection to prevent screenshots and protect application previews in supported Android windows.

Sensitive information is also kept out of the clipboard.

**5. Permission Management**

The application provides notification permission management, including:

- Requesting notification permission.
- Checking current permission status.
- Handling permanently denied permissions.
- Opening application settings.

**6. Secure Notifications**

Notifications use generic content rather than displaying private user information.

The notification configuration uses `NotificationVisibility.private` to limit sensitive information displayed on the lock screen.

---

### ✧ PART III — ADVANCED APPLICATION SECURITY

**1. Secure Web Content**

Secure web content should only be displayed through trusted HTTPS links.

External image resources should be checked to ensure that they use trusted HTTPS URLs before being displayed.

**2. APK Build & Code Obfuscation**

A release APK can be generated using Flutter's obfuscation options to make reverse engineering more difficult.

Example build command:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
```

**3. Biometric Authentication**

Biometric verification can provide an additional authentication layer before granting access to sensitive profile information.

**4. Overall Application Hardening**

The project combines authentication, secure storage, TLS communication, privacy controls and permission handling to improve the application's security posture.

---

## 💗 04. TECHNOLOGY STACK

<div align="center">

| Category | Technologies |
|:--|:--|
| Mobile Development | Flutter, Dart |
| Backend Communication | REST API, HTTP |
| Database | SQL, SQLite |
| Local Database | Sqflite |
| Authentication | JWT (HS256) |
| Password Protection | SHA-256 client-side hashing; server-side password hashing |
| Secure Storage | Flutter Secure Storage |
| Preferences | Shared Preferences |
| Network Security | HTTPS, TLS, certificate validation |
| Notifications | Flutter Local Notifications |
| Permissions | Permission Handler |
| Development Tools | Android Studio, VS Code, Git |

</div>

---

## 🎀 05. PROJECT ARCHITECTURE

```text
fashion_store/
│
├── assets/
│   └── cert.pem
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── cart_screen.dart
│   │   ├── product_details_screen.dart
│   │   ├── update_price_screen.dart
│   │   ├── notification_page.dart
│   │   ├── privacy_page.dart
│   │   └── storage_page.dart
│   │
│   ├── services/
│   │   ├── api_client.dart
│   │   ├── auth_service.dart
│   │   ├── app_preferences.dart
│   │   └── product_api.dart
│   │
│   ├── models/
│   │   └── product.dart
│   │
│   └── database/
│       └── database_helper.dart
│
├── products_lab/
│   └── Backend implementation
│
├── LUNA-pink-showcase.html
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

---

## 🌷 06. INSTALLATION & EXECUTION

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git
- Python or the backend runtime required by your API
- SQL database configured for the backend

### Step 01 — Clone the repository

```bash
git clone https://github.com/had200/secure_fashion_store.git
cd secure_fashion_store
```

### Step 02 — Install Flutter dependencies

```bash
flutter pub get
```

### Step 03 — Configure the backend

Configure the REST API, database connection, authentication settings and HTTPS certificate according to your local environment.

Make sure the API is running and accessible from the mobile application.

### Step 04 — Run the application

```bash
flutter run
```

### Step 05 — Analyze the project

```bash
flutter analyze
```

---

## ✨ 07. SECURITY TESTING CHECKLIST

The following checklist maps the practical assignment requirements to the corresponding implementation areas.

| Requirement | Implementation area |
|:--|:--|
| SQL Injection | Backend database layer |
| DoS / DDoS | API protection layer |
| Protected sessions | `auth_service.dart` |
| Authorization roles | Backend and database |
| HTTPS / TLS | `api_client.dart` |
| Hide / show sensitive fields | `privacy_page.dart`, `login_screen.dart` |
| Secure storage | `app_preferences.dart`, `storage_page.dart` |
| Shared Preferences | `app_preferences.dart` |
| Keyboard protection | `login_screen.dart` |
| Screenshot protection | `privacy_page.dart` |
| Permission handling | `notification_page.dart` |
| Secure notifications | `notification_page.dart` |
| Secure WebView | Web content integration |
| Image URL validation | Web content integration |
| APK obfuscation | Flutter release build |
| Biometric authentication | Profile authentication integration |

---

## 🩷 08. PROJECT OBJECTIVES

The main objective of SECURE FASHION — LUNA is to demonstrate how security mechanisms can be integrated into a mobile application without compromising usability.

The project focuses on:

- Protecting user credentials and private information.
- Securing communication between the mobile application and its backend.
- Managing authentication sessions and access control.
- Reducing the risks associated with insecure data storage.
- Protecting sensitive information displayed on mobile devices.
- Applying security principles throughout the application lifecycle.

---

## 🎀 09. FUTURE IMPROVEMENTS

Potential improvements include:

- Stronger server-side authorization and access control.
- Automated security testing.
- More comprehensive API rate limiting.
- Biometric authentication for sensitive operations.
- Secure WebView integration with strict URL validation.
- Improved monitoring and security logging.
- Additional protection against reverse engineering.

---

<div align="center">

## ♡ SECURE FASHION — LUNA ♡

### A little pink. A lot of purpose. Security in every detail.

<img src="https://img.shields.io/badge/MADE%20WITH-FLUTTER-E8A0BF?style=flat-square&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/BUILT%20WITH-CARE-D9A0B5?style=flat-square" />
<img src="https://img.shields.io/badge/FOCUSED%20ON-SECURITY-C77D9A?style=flat-square" />

*Where elegance meets cybersecurity.*

</div>
