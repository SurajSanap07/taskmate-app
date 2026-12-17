# TaskMate – Personal Task Management App

TaskMate is a personal task management mobile application developed using Flutter, Node.js, Express.js and MongoDB.

It helps users organize their daily activities, manage deadlines, track task progress and improve productivity.

## Features

### Authentication
- User registration and login.
- Secure password hashing using bcrypt.
- JWT-based authentication.
- Profile update and password change.

### Task Management
- Create, view, update and delete tasks.
- Set task title and description.
- Set priority: Low, Medium and High.
- Set due date and time.
- Mark tasks as completed or reopen them.

### Dashboard
- Total tasks, completed tasks and pending tasks.
- Overdue and upcoming task counts.
- Search tasks by title.
- Filter tasks by status.

### Security
- Each task belongs to its creator.
- JWT authentication protects task routes.
- Backend checks task ownership during read, update and delete operations.
- Passwords are stored as bcrypt hashes.
- Environment variables are used for sensitive configuration.

## Technology Stack

| Component | Technology |
|---|---|
| Mobile App | Flutter, Dart |
| Backend | Node.js, Express.js |
| Database | MongoDB |
| Authentication | JWT, bcrypt |
| API Communication | REST API |
| Local Storage | SharedPreferences |
| HTTP Client | HTTP package |

## Project Structure

```text
taskmate-app/
├── lib/
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── profile_screen.dart
│   ├── services/
│   │   └── api_service.dart
│   └── main.dart
│
├── server/
│   ├── models/
│   │   ├── User.js
│   │   └── Task.js
│   ├── middleware/
│   │   └── authMiddleware.js
│   ├── routes/
│   │   ├── authRoutes.js
│   │   └── taskRoutes.js
│   ├── .env.example
│   ├── package.json
│   └── server.js
│
├── android/
├── pubspec.yaml
└── README.md
```

## Prerequisites

Install the following before running the project:

- Flutter SDK
- Dart SDK
- Node.js and npm
- MongoDB
- Android Studio or VS Code

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/SurajSanap07/taskmate-app.git
cd taskmate-app
```

### 2. Configure the backend

```bash
cd server
npm install
```

Create a `.env` file inside the `server` folder using `.env.example` as a template.

Configure the following variables:

```env
PORT=5000
MONGO_URI=mongodb://127.0.0.1:27017/taskmate_db
JWT_SECRET=your_private_secret_key
```

Use a strong, private JWT secret. Never upload your actual `.env` file to GitHub.

### 3. Start MongoDB

Make sure your MongoDB service is running.

### 4. Start the backend server

```bash
npm run dev
```

The backend will run at:

```text
http://localhost:5000
```

### 5. Run the Flutter application

Open another terminal in the project root:

```bash
flutter pub get
flutter run
```

For the Android emulator, the API base URL is configured as:

```text
http://10.0.2.2:5000/api
```

## API Endpoints

### Authentication

| Method | Endpoint | Description |
|---|---|---|
| POST | /api/auth/register | Register a new user |
| POST | /api/auth/login | User login |
| GET | /api/auth/profile | Get user profile |
| PUT | /api/auth/profile | Update profile |
| PUT | /api/auth/change-password | Change password |

### Tasks

| Method | Endpoint | Description |
|---|---|---|
| POST | /api/tasks | Create a task |
| GET | /api/tasks | Get logged-in user's tasks |
| PUT | /api/tasks/:id | Update a task |
| DELETE | /api/tasks/:id | Delete a task |

All task endpoints require a valid JWT authentication token.

## Security and Data Privacy

TaskMate uses user-specific task ownership. The backend identifies the logged-in user through the JWT token and restricts task operations to that user's records.

A user cannot access, update or delete another user's tasks through the task API.

Passwords are hashed using bcrypt before being stored in MongoDB.

## Screenshots


## Application Screenshots

### 1. Login Screen
![Login Screen](screenshots/login.png)

### 2. Registration Screen
![Registration Screen](screenshots/register.png)

### 3. Dashboard
![Dashboard](screenshots/dashboard.png)

### 4. Add / Edit Task
![Add Task](screenshots/add_task.png)

### 5. Profile Screen
![Profile](screenshots/profile.png)



**Developer:** Suraj Dilip Sanap

MCA Student  
Sterling Institute of Management Studies, Nerul, Navi Mumbai.

- GitHub: [SurajSanap07](https://github.com/SurajSanap07)
- LinkedIn: [Connect with me](https://www.linkedin.com/in/suraj-sanap-3a9581329/)

---

**Project:** TaskMate – Personal Task Management App  
**Purpose:** Winter Internship Project – GetFly Technologies