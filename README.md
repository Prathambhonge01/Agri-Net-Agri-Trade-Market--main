# 🌾 AgriNet — Digital Agricultural Marketplace

AgriNet is a **full-stack digital marketplace** connecting farmers directly with buyers. Built with **Flutter** (mobile + web) and a **Node.js/Express** backend with **MySQL**, it provides quality-verified crop trading, soil testing, equipment booking, digital payments, and more.

---

## ✨ Features

### For Farmers
- **Sell Crops** — List crops with quality grades and pricing
- **Quality Check** — AI-assisted crop quality assessment via image analysis
- **Soil Testing** — Book soil tests and view detailed results (pH, N/P/K)
- **Crop Advisory** — Expert farming advice and alerts
- **Equipment Booking** — Rent agricultural equipment with date selection
- **Training Videos** — Learn modern farming techniques
- **Payments & Wallet** — Track earnings and manage digital wallet

### For Buyers
- **Browse Marketplace** — Search and filter available crops
- **Place Orders** — Order directly from verified farmers
- **Delivery Tracking** — Track order delivery status
- **Quality Reports** — View quality certifications
- **Payments** — Secure transaction history

### Common
- **User Authentication** — Phone-based registration with JWT tokens
- **Profile Management** — Edit personal, farm/business, and bank details
- **Digital Wallet** — Add funds, send money, view transaction history

---

## 🏗 Architecture

```
┌─────────────────────┐     HTTP/REST     ┌─────────────────────┐
│   Flutter App       │ ◄──────────────► │  Node.js Backend    │
│   (Android/iOS/Web) │                   │  (Express.js)       │
│                     │                   │                     │
│  • Provider State   │                   │  • JWT Auth         │
│  • Material 3 UI    │                   │  • REST API         │
│  • Dio/HTTP Client  │                   │  • bcrypt Passwords │
└─────────────────────┘                   └────────┬────────────┘
                                                   │
                                          ┌────────▼────────────┐
                                          │   MySQL Database    │
                                          │   (agrinet_db)      │
                                          │                     │
                                          │  • users, farmers   │
                                          │  • buyers, wallets  │
                                          │  • crop_listings    │
                                          │  • equipment        │
                                          │  • soil_tests       │
                                          └─────────────────────┘
```

---

## 🛠 Technology Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter 3.x (Dart ≥3.0) |
| **State Management** | Provider |
| **Networking** | http, Dio |
| **Local Storage** | SharedPreferences, FlutterSecureStorage |
| **Backend** | Node.js, Express.js |
| **Database** | MySQL (mysql2/promise) |
| **Authentication** | JWT (jsonwebtoken), bcrypt |
| **Platforms** | Android, iOS, Web |

---

## 📁 Project Structure

```
agrinet/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── config/
│   │   ├── app_config.dart          # API URLs & environment config
│   │   └── color_constants.dart     # App color palette
│   ├── core/services/
│   │   ├── api_service.dart         # Dio-based API client (alternate)
│   │   └── storage_service.dart     # Secure & shared storage
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── crop_model.dart
│   │   └── quality_model.dart
│   ├── providers/
│   │   └── auth_provider.dart       # Authentication state
│   ├── services/
│   │   └── api_service.dart         # HTTP-based API client (active)
│   └── screens/
│       ├── splash_screen.dart
│       ├── home_screen.dart
│       ├── login_screen.dart
│       ├── register_screen.dart
│       ├── farmer_dashboard.dart
│       ├── buyer_dashboard.dart
│       ├── crop_listing_screen.dart
│       ├── quality_check_screen.dart
│       ├── farmer/                  # Farmer-specific screens
│       ├── buyer/                   # Buyer-specific screens
│       └── common/                  # Shared screens
├── backend/
│   ├── server.js                    # Express API server
│   ├── package.json
│   └── .env.example                 # Environment template
├── android/                         # Android platform
├── ios/                             # iOS platform
├── web/                             # Flutter Web
├── assets/images/                   # App assets
├── test/                            # Widget tests
└── pubspec.yaml                     # Flutter dependencies
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.0
- [Node.js](https://nodejs.org/) ≥ 16
- [MySQL](https://dev.mysql.com/downloads/) ≥ 8.0
- Android Studio / Xcode (for mobile)
- Chrome (for web)

### 1. Clone the Repository

```bash
git clone https://github.com/KartikPrasad05/Agri-Net-Agri-Trade-Market-.git
cd Agri-Net-Agri-Trade-Market-
```

### 2. Set Up the Database

Create a MySQL database named `agrinet_db` and run the required table migrations. The backend will create necessary tables on first run.

### 3. Set Up the Backend

```bash
cd backend
cp .env.example .env
# Edit .env with your database credentials and JWT secret
npm install
npm start
```

The backend server starts at `http://localhost:5000`.

### 4. Set Up Flutter

```bash
# From project root
flutter pub get
```

### 5. Run the App

**Android/iOS:**
```bash
flutter run
```

**Web:**
```bash
flutter run -d chrome
```

**Custom API URL:**
```bash
flutter run --dart-define=API_BASE_URL=https://your-api-server.com/api
```

---

## 🔐 Environment Variables

### Backend (`backend/.env`)

| Variable | Description |
|---|---|
| `PORT` | Server port (default: 5000) |
| `DB_HOST` | MySQL host |
| `DB_PORT` | MySQL port (default: 3306) |
| `DB_USER` | MySQL username |
| `DB_PASSWORD` | MySQL password |
| `DB_NAME` | Database name |
| `JWT_SECRET` | Secret key for JWT tokens |

### Flutter (compile-time)

| Define | Description |
|---|---|
| `API_BASE_URL` | Override the API base URL |

---

## 📸 Screenshots

<!-- Add screenshots here -->
*Screenshots coming soon*

---

## 🌐 Deployment

### Backend Deployment

The Node.js backend can be deployed on:
- [Railway](https://railway.app)
- [Render](https://render.com)
- [Heroku](https://heroku.com)
- Any VPS with Node.js and MySQL

### Flutter Web Deployment

```bash
flutter build web --dart-define=API_BASE_URL=https://your-api.com/api
```

Deploy the `build/web/` folder to:
- [Firebase Hosting](https://firebase.google.com/docs/hosting)
- [Vercel](https://vercel.com)
- [Netlify](https://netlify.com)

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is for educational purposes.

---

## 👥 Authors

- **Kartik Prasad** — [GitHub](https://github.com/KartikPrasad05)