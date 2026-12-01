# 🎓 College App – VIIT

A centralized college management mobile application developed using **Flutter and Firebase** to simplify academic information access and college communication for students.

The application provides student authentication, an admin notice board, academic timetables, and marksheet management with PDF generation.

## 🚀 Features

- **Student Authentication:** Student login using Firebase Authentication.
- **Admin Notice Board:** Centralized platform for publishing college announcements.
- **Timetable Management:** Students can view their academic timetables.
- **Marksheet Display:** Access and view academic marksheets.
- **PDF Generation:** Generate marksheet documents in PDF format.
- **Real-Time Database:** Firebase integration for managing and synchronizing college information.
- **Navigation Architecture:** Structured navigation for smooth application flow.
- **Consistent UI:** Reusable components and a consistent application theme.

## 🛠️ Tech Stack

| Technology | Usage |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Programming language |
| Firebase Core | Firebase integration |
| Firebase Authentication | Student authentication |
| Firebase Realtime Database | Real-time data management |
| PDF Generation | Marksheet PDF creation |

## 📂 Project Modules

### 1. Authentication
- Student login.
- Firebase Authentication integration.
- Authentication-based access.

### 2. Admin Notice Board
- Display college announcements.
- Centralized notice management.
- Keep students updated with important information.

### 3. Timetable
- Display academic schedules.
- Easy access to timetable information.

### 4. Marksheet
- Display student marksheets.
- Generate marksheet PDFs.

## 🏗️ Application Architecture

```text
             College App
                  |
             Flutter UI
                  |
           Application Logic
                  |
               Firebase
              /        \
      Authentication   Realtime DB
                          |
                  Academic Information
                   /       |       \
                Notices Timetable Marksheets
                                      |
                                 PDF Generation
```

## ⚙️ Installation & Setup

### 1. Clone the repository

```bash
git clone https://github.com/AkshayPangarkar/College-App.git
```

### 2. Navigate to the project directory

```bash
cd College-App
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

- Create a project in Firebase Console.
- Register your Flutter application.
- Configure Firebase Authentication.
- Configure Firebase Realtime Database.
- Add the required Firebase configuration files.

### 5. Run the application

```bash
flutter run
```

## 📚 Key Learning Outcomes

- Flutter cross-platform development.
- Firebase Authentication integration.
- Firebase Realtime Database operations.
- Application navigation and UI architecture.
- PDF generation.
- Building practical college management solutions.

## 👨‍💻 Developer

**Akshay Pangarkar**

- GitHub: [AkshayPangarkar](https://github.com/AkshayPangarkar)
- LinkedIn: [Akshay Pangarkar](https://linkedin.com/in/akshay-pangarkar-575382290)

---

⭐ If you find this project useful, consider giving it a star!
