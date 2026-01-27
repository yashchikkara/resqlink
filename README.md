# ResQLink 🚨  
**Offline Disaster Communication & Management System**

ResQLink is a disaster management application designed to enable **reliable communication when internet and cellular networks fail**.  
It allows victims, rescue teams, and administrators to coordinate efficiently using **offline-first technologies** such as Bluetooth and local device networking.

---

## 🧩 Problem Statement
During natural or man-made disasters, communication infrastructure often collapses.  
Victims are unable to send SOS messages, rescue teams lack real-time information, and authorities cannot coordinate effectively.

**ResQLink solves this by enabling offline communication and coordination during disasters.**

---

## 💡 Solution Overview
ResQLink is a **multi-platform, offline-capable disaster response app** that allows:
- Victims to send SOS alerts and hazard reports
- Rescue teams to locate victims and coordinate efforts
- Administrators to manage and monitor disaster operations

The app works **without internet access** using Bluetooth-based communication and local networking.

---

## 👥 User Roles
ResQLink supports **three types of users**:

### 1️⃣ Victim
- Send SOS alerts
- Share live location (last known coordinates)
- Report hazards (fire, flood, debris, etc.)
- Communicate via offline Bluetooth chat

### 2️⃣ Rescue Team
- Receive SOS alerts
- View victim locations
- Communicate with victims offline
- Coordinate with other rescue members

### 3️⃣ Admin
- Manage users (victims & rescue teams)
- Monitor active disasters
- View reported hazards
- Oversee rescue operations

---

## ✨ Features
- 🔌 **Offline Communication (Bluetooth-based)**
- 📍 **Live / Last Known Location Sharing**
- 🚨 **SOS Alert System**
- ⚠️ **Hazard Reporting**
- 💬 **Bluetooth Chat**
- 🔐 **Role-Based Authentication**
- 🧭 **Disaster Management Dashboard**

---

## 🛠️ Tech Stack
- **Flutter** – Cross-platform UI
- **Dart** – Application logic
- **C / C++** – Low-level communication & performance modules
- **CMake** – Native build system
- **Swift** – iOS platform integration
- **Bluetooth APIs** – Offline device-to-device communication

---

## 🧱 Architecture Overview
- **Flutter UI Layer** for cross-platform experience
- **Native Modules (C/C++ & Swift)** for Bluetooth & hardware-level access
- **Role-based authentication system**
- **Offline-first communication design**

---

## 🚀 Installation & Setup

### Prerequisites
- Flutter SDK
- Android Studio / Xcode
- CMake
- Bluetooth-enabled device

### Steps
```bash
git clone https://github.com/your-username/resqlink.git
cd resqlink
flutter pub get
flutter run
