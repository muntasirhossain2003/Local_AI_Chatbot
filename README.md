# 🤖 AI Chat App

A modern Flutter application for chatting with local AI models powered by **Ollama**. Features real-time streaming responses, persistent chat history, smooth animations, and a clean, intuitive interface.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Mobile%20%7C%20Desktop-green.svg)

## ✨ Features

### 💬 Chat Features

- **Real-time Streaming Responses** - See AI responses as they're generated
- **Multiple AI Models** - Switch between different Ollama models (gemma:2b, llama2, etc.)
- **Smart Text Formatting** - Automatically cleans markdown syntax for readable responses
- **Selectable Text** - Easy copy/paste of messages
- **Message History** - Full conversation context maintained

### 📁 Session Management

- **Multiple Chat Sessions** - Create and manage unlimited conversations
- **Persistent Storage** - All chats saved locally using Sembast
  - Web: IndexedDB storage
  - Mobile/Desktop: Local file-based database
- **Auto-save** - Messages automatically saved in real-time
- **Smart Titles** - Chat titles auto-generated from first message
- **Session Switching** - Seamlessly switch between different conversations
- **Delete Chats** - Remove unwanted conversations with confirmation
- **Staggered Animations** - Smooth entrance animations for history items

### 🎨 User Interface

- **Onboarding Screen** - Welcome tutorial for first-time users
- **Splash Screen** - Professional branded loading screen
- **Sidebar Navigation** - Easy access to all chat sessions
- **Responsive Design** - Works on all screen sizes
- **Material Design 3** - Modern, clean UI
- **Visual Indicators** - Clear active chat highlighting
- **Loading States** - Smooth loading indicators
- **Smooth Animations** - Flutter Animate for polished UI transitions
  - Fade-in effects for chat history items
  - Slide animations with staggered timing
  - Natural easing curves for professional feel

### 🔧 Technical Features

- **Cross-Platform Support** - Works on Web, Android, iOS, Windows, macOS, Linux
- **Smart Database Layer** - Robust Sembast implementation
  - Automatic platform detection (web vs native)
  - Database health checks and validation
  - Retry logic for failed operations
  - Concurrent initialization protection
- **IndexedDB Storage** (Web) - Fast, browser-based local storage
- **File-based Storage** (Mobile/Desktop) - Persistent local database
- **Enhanced Error Handling** - Comprehensive try-catch with logging
- **Graceful Degradation** - Safe fallbacks for all operations
- **Debug Logging** - Detailed console logs for troubleshooting
- **Efficient Rendering** - Optimized for performance

## 🚀 Getting Started

### Prerequisites

1. **Flutter SDK** (3.0 or higher)

   ```bash
   flutter --version
   ```

2. **Ollama** - Local AI runtime

   - Download from [ollama.ai](https://ollama.ai)
   - Install and run: `ollama serve`
   - Pull a model: `ollama pull gemma:2b`

3. **Chrome Browser** - For web testing (or any modern browser)
4. **Device/Emulator** - For mobile testing (optional)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/muntasirhossain2003/Local_AI_Chatbot.git
   cd ai_chat_app
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Ensure Ollama is running**

   ```bash
   ollama serve
   ```

   Default URL: `http://localhost:11434`

4. **Run the app**

   For Web:

   ```bash
   flutter run -d chrome
   ```

   For Mobile (Android):

   ```bash
   flutter run -d android
   ```

   For Mobile (iOS):

   ```bash
   flutter run -d ios
   ```

   For Desktop:

   ```bash
   flutter run -d windows  # or macos, or linux
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  ollama_dart: ^0.2.0 # Ollama API client for AI models
  sembast: ^3.7.1 # NoSQL database (includes IO support)
  sembast_web: ^2.4.0 # Web-specific Sembast implementation
  path_provider: ^2.1.1 # Get platform-specific directories
  path: ^1.8.3 # Path manipulation utilities
  flutter_animate: ^4.5.0 # Animation library for smooth UI transitions
  http: latest # HTTP client for API requests
```

## 🏗️ Project Structure

```
lib/
├── main.dart              # Main application file
│   ├── SplashScreenWrapper     # Splash screen with logo
│   ├── ChatHomeScreen          # Main screen with drawer
│   ├── ChatScreen              # Individual chat interface
│   ├── MessageBubble           # Message display widget
│   ├── ChatSession             # Chat session model
│   ├── Message                 # Message model
│   └── ChatDatabase            # Sembast database service
│
assets/
└── images/
    └── ai_chatbot_logo.jpeg   # App logo for splash screen
```

## 🎯 Usage

### Creating a New Chat

1. Click the **hamburger menu** (☰) to open the sidebar
2. Click **"New Chat"** button
3. Start typing your message
4. Chat title will auto-generate from your first message

### Switching Between Chats

1. Open the sidebar
2. Browse **"Previous Chats"** section
3. Click on any chat to load it
4. Active chat is highlighted in blue

### Deleting a Chat

1. Open the sidebar
2. Find the chat you want to delete
3. Click the **trash icon** (🗑️)
4. Confirm deletion in the dialog

### Changing AI Model

1. At the top of the chat, find the **Model dropdown**
2. Click to see available models
3. Select your preferred model
4. Click **refresh icon** to reload model list

### Clearing Current Chat

1. Click the **delete icon** in the toolbar
2. Confirm to clear all messages in current chat
3. Chat session remains but messages are cleared

## 🛠️ Configuration

### Changing Ollama Server URL

Edit `lib/main.dart`:

```dart
final String _baseUrl = 'http://localhost:11434';  // Change this
```

### Adding More AI Models

Pull models from Ollama:

```bash
ollama pull llama2
ollama pull codellama
ollama pull mistral
```

Models will automatically appear in the dropdown.

### Customizing Splash Screen

Replace `assets/images/ai_chatbot_logo.jpeg` with your own logo.

## 🌐 Web Deployment

### Build for Production

```bash
flutter build web
```

### Deploy to Firebase Hosting

```bash
firebase init hosting
firebase deploy
```

### Deploy to GitHub Pages

```bash
flutter build web --base-href "/your-repo-name/"
# Copy build/web to gh-pages branch
```

## 🐛 Troubleshooting

### Ollama Connection Issues

- **Error:** "Could not connect to Ollama"
- **Solution:** Ensure Ollama is running: `ollama serve`
- Check if accessible: `curl http://localhost:11434`
- **Mobile Note:** Use your computer's IP address instead of `localhost`

### No Models Available

- **Error:** Empty model dropdown
- **Solution:** Pull at least one model: `ollama pull gemma:2b`
- Restart the app after pulling models
- Check Ollama is serving: `ollama list`

### Database Issues (Sembast)

- **Error:** "Error loading chat history" or "Database initialization failed"
- **Solutions:**
  - **Web:** Clear browser cache and IndexedDB
    - Chrome DevTools → Application → Storage → Clear site data
  - **Mobile/Desktop:** Clear app data or reinstall
  - Check debug logs for specific error messages
  - The app has automatic retry logic (3 attempts)
- **Database Health Check:** Look for "Database initialized successfully" in logs

### Platform-Specific Issues

#### Web

- Ensure you're using a modern browser (Chrome, Firefox, Edge)
- Check browser console for errors (F12)

#### Mobile (Android/iOS)

- Ensure path_provider has proper permissions
- Check app has storage permissions
- For iOS, ensure minimum deployment target is met

#### Desktop (Windows/macOS/Linux)

- Ensure Flutter desktop support is enabled
- Check file system permissions for database storage

### Asset Loading Issues

- **Error:** "Failed to load asset"
- **Solution:**
  - Ensure logo file exists at `assets/images/ai_chatbot_logo.jpeg`
  - Check `pubspec.yaml` has correct asset paths
  - Run `flutter clean` and `flutter pub get`
  - Rebuild the app

## 🎨 Customization

### Changing Theme Colors

Edit `lib/main.dart`:

```dart
theme: ThemeData(
  primarySwatch: Colors.blue,  // Change color
  useMaterial3: true,
),
```

### Modifying Splash Screen Duration

Edit `lib/main.dart`:

```dart
await Future.delayed(const Duration(seconds: 3));  // Change duration
```

### Adjusting Message Styling

Edit `MessageBubble` widget in `lib/main.dart`:

```dart
style: TextStyle(
  color: message.isUser ? Colors.white : Colors.black87,
  fontSize: 16,  // Adjust font size
  height: 1.4,   // Adjust line height
),
```

## 📝 Features Roadmap

### Completed ✅

- [x] Cross-platform support (Web, Mobile, Desktop)
- [x] Robust database layer with error handling
- [x] Smooth animations for UI elements
- [x] Onboarding screen for new users
- [x] Staggered entrance animations for chat history

### Planned 🚀

- [ ] Export chat history to PDF/Text
- [ ] Search within conversations
- [ ] Markdown rendering option
- [ ] Voice input support
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Chat sharing functionality
- [ ] Image generation support
- [ ] Code syntax highlighting
- [ ] File attachment support

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🎉 Recent Updates

### v2.0 - Enhanced Stability & Animations

- ✨ **Smooth Animations**: Added staggered fade-in and slide animations for chat history using Flutter Animate
- � **Robust Database**: Complete rewrite of Sembast implementation with:
  - Cross-platform support (Web, Mobile, Desktop)
  - Database health checks and validation
  - Automatic retry logic (up to 3 attempts)
  - Comprehensive error handling
  - Debug logging for troubleshooting
- 📱 **True Multi-Platform**: Now works seamlessly on all platforms with platform-specific optimizations
- 🛡️ **Enhanced Reliability**: Graceful error handling prevents crashes, returns safe defaults

## �🙏 Acknowledgments

- [Ollama](https://ollama.ai) - Local AI runtime
- [Flutter](https://flutter.dev) - UI framework
- [Sembast](https://pub.dev/packages/sembast) - NoSQL database
- [Flutter Animate](https://pub.dev/packages/flutter_animate) - Animation library
- [Material Design](https://material.io) - Design system

## 📧 Contact

For questions or support, please open an issue on GitHub.

---

**Made with ❤️ using Flutter and Ollama**
