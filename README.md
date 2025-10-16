# Flex & Glow - AI Skincare & Face Yoga App

An advanced Flutter application that combines AI-powered skin analysis with personalized skincare routines and face yoga exercises.

## Features

### 🔍 AI Skin Analysis
- Real-time skin condition detection using TensorFlow Lite
- Analysis of 12+ skin conditions including acne, pigmentation, wrinkles, and more
- Visual overlay of detected areas
- Personalized skincare recommendations based on analysis

### ⏰ Smart Reminders
- Customizable skincare reminders with multiple applications per day
- Set reminders to repeat 1-6 times daily with adjustable intervals
- Notification system for consistent skincare routine
- Edit and manage all reminders

### 🧘 Face Yoga
- Comprehensive face yoga exercise library
- Step-by-step guided exercises
- Progress tracking for face yoga routines
- Visual demonstrations

### 🤖 AI Chatbot
- Intelligent skincare assistant powered by AI
- Personalized advice based on skin analysis
- 24/7 skincare consultation

### 🏥 Clinic Finder
- Locate nearby dermatologists and skincare clinics
- Google Maps integration
- Clinic details and contact information

## Technology Stack

- **Flutter**: Cross-platform mobile development
- **TensorFlow Lite**: On-device AI skin analysis
- **Firebase**: Authentication and data storage
- **Google ML Kit**: Face detection and analysis
- **Shared Preferences**: Local data storage
- **Local Notifications**: Reminder system

## Screenshots

*(Add screenshots of your app here)*

## Installation

### Prerequisites
- Flutter SDK 3.0 or higher
- Android Studio or VS Code
- Android/iOS device or emulator

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/flexx-gloww-skincare-app.git
   ```
2. Navigate to the project directory:
   ```bash
   cd flexx-gloww-skincare-app
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## Uploading to GitHub

To upload this project to your GitHub account:

1. Create a new repository on GitHub (do NOT initialize with README)
2. Run the `UPLOAD_TO_GITHUB.bat` file in this project directory
3. Follow the prompts to enter your repository URL
4. If prompted for authentication, use a Personal Access Token instead of your password

For detailed instructions, see [GITHUB_UPLOAD_INSTRUCTIONS.md](GITHUB_UPLOAD_INSTRUCTIONS.md)

## Key Components

### Skin Analysis
- Uses a trained neural network model for real-time skin condition detection
- Processes facial images to identify various skin issues
- Provides percentage-based analysis of skin conditions

### Reminder System
- Allows setting reminders for 1-6 applications per day
- Customizable intervals between reminders
- Full CRUD operations for reminders (Create, Read, Update, Delete)

### Face Yoga
- Comprehensive library of face exercises
- Guided step-by-step instructions
- Progress tracking features

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

For support or queries, please open an issue on GitHub.