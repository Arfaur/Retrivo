# Retrivo – Lost & Found Mobile Application

**Retrivo** is a community-driven Lost & Found mobile application built using Flutter and Firebase. It helps people report lost belongings, share information about found items, and reconnect lost possessions with their rightful owners.

The platform provides a simple and user-friendly interface where users can create posts, browse recent listings, search for items, and manage their own posts.

## 🚀 Features

### 🏠 Home Page
- Displays the latest Lost and Found posts.
- Browse items shared by other users.
- Search for lost or found belongings.
- Easy navigation between application sections.

### 🔍 Lost & Found
- View all reported lost and found items.
- Search for items using relevant information.
- Check item descriptions and locations.
- Connect with the community to recover belongings.

### ✍️ Create and Manage Posts
Users can create posts with the following information:
- **Image:** Upload an image from the device gallery or use a supported image URL.
- **Caption:** Add a description of the lost or found item.
- **Location:** Specify where the item was lost or found.

Users can also:
- View their uploaded posts.
- Edit existing posts.
- Delete their posts.

### 👤 User Profile
- View personal account information.
- Display name and email address.
- Manage phone number and profile picture.
- Update profile details.

### 🔐 Authentication
- User registration.
- Email and password login.
- Google Sign-In integration.
- Secure authentication using Firebase Authentication.
- Logout functionality.

### 🌐 Real-Time Updates
- Firebase Firestore integration.
- Real-time post updates.
- Cloud-based user and post data storage.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Programming language |
| Firebase Authentication | User registration and login |
| Cloud Firestore | User and post database |
| Cloudinary | Image and profile picture hosting |
| Google Sign-In | Google account authentication |
| Android Studio | Development environment |

## 📱 Application Navigation

Retrivo provides four main navigation sections:

1. **Home:** Explore the latest Lost and Found posts.
2. **My Posts:** Manage your uploaded posts.
3. **Create Post:** Report a lost or found item.
4. **Profile:** View and update your account information.

## ⚙️ Getting Started

Follow these steps to run Retrivo on your local machine.

### 1. Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- Android Studio
- Android Emulator or a physical Android device
- Firebase account

### 2. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Navigate to the project directory:

```bash
cd Retrivo
```

### 3. Install Dependencies

Run:

```bash
flutter pub get
```

### 4. Firebase Configuration

To connect your own Firebase project:

1. Visit the [Firebase Console](https://console.firebase.google.com/).
2. Create a Firebase project.
3. Register an Android application using your Android package name.
4. Download the `google-services.json` file.
5. Place the file inside:

```text
android/app/google-services.json
```

6. Enable Firebase Authentication providers that your application uses.
7. Create a Cloud Firestore database.
8. Configure appropriate Firestore security rules.

### 5. Cloudinary Configuration

Create a Cloudinary account and configure the application with your own Cloudinary credentials and upload settings.

Keep private credentials out of your public GitHub repository.

### 6. Run the Application

Connect an Android device or start an emulator.

Execute:

```bash
flutter run
```

## 📂 Project Structure

```text
Retrivo/
│
├── android/
│   └── app/
│
├── lib/
│   ├── authentication/
│   │   ├── auth.dart
│   │   ├── login.dart
│   │   ├── signup.dart
│   │   └── forgot_password.dart
│   │
│   ├── components/
│   ├── controller/
│   ├── views/
│   ├── widget/
│   ├── user_model.dart
│   └── main.dart
│
├── images/
├── pubspec.yaml
└── README.md
```

## 🔒 Security

- Firebase Authentication handles user authentication.
- Firestore security rules should restrict access to authorized users.
- Cloudinary credentials and private configuration details should not be committed to GitHub.
- Users should only be allowed to modify data they are authorized to access.

## 🔮 Future Improvements

The following features can be considered for future versions:

- Push notifications for matching lost and found items.
- Smart Lost & Found item matching.
- Location-based item discovery.
- In-app messaging between users.
- Improved search and filtering.
- Admin dashboard and report management.
- AI-powered image and description matching.

## 🤝 Contribution

Contributions and suggestions are welcome.

1. Fork the repository.
2. Create a new branch:

```bash
git checkout -b feature-name
```

3. Commit your changes:

```bash
git commit -m "Add new feature"
```

4. Push your branch:

```bash
git push origin feature-name
```

5. Open a Pull Request.

## 📄 License

Add your preferred open-source license before publishing the project publicly.

---

**Retrivo – Helping Lost Things Find Their Way Home.**