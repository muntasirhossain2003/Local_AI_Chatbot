# 🤖 AI Chat App

A modern Flutter web application for chatting with local AI models powered by **Ollama**. Features real-time streaming responses, persistent chat history, and a clean, intuitive interface.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Web-green.svg)

## ✨ Features

### 💬 Chat Features

- **Real-time Streaming Responses** - See AI responses as they're generated
- **Multiple AI Models** - Switch between different Ollama models (gemma:2b, llama2, etc.)
- **Smart Text Formatting** - Automatically cleans markdown syntax for readable responses
- **Selectable Text** - Easy copy/paste of messages
- **Message History** - Full conversation context maintained

### 📁 Session Management

- **Multiple Chat Sessions** - Create and manage unlimited conversations
- **Persistent Storage** - All chats saved locally using Sembast (IndexedDB for web)
- **Auto-save** - Messages automatically saved in real-time
- **Smart Titles** - Chat titles auto-generated from first message
- **Session Switching** - Seamlessly switch between different conversations
- **Delete Chats** - Remove unwanted conversations with confirmation

### 🎨 User Interface

- **Splash Screen** - Professional branded loading screen
- **Sidebar Navigation** - Easy access to all chat sessions
- **Responsive Design** - Works on all screen sizes
- **Material Design 3** - Modern, clean UI
- **Visual Indicators** - Clear active chat highlighting
- **Loading States** - Smooth loading indicators

### 🔧 Technical Features

- **Web-Optimized** - Built specifically for Chrome/web browsers
- **IndexedDB Storage** - Fast, browser-based local storage
- **Error Handling** - Graceful error messages and recovery
- **Platform Detection** - Automatic web/mobile detection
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

3. **Chrome Browser** - For web testing

### Installation

1. **Clone the repository**

   ```bash
   git clone <your-repo-url>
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
   ```bash
   flutter run -d chrome
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  ollama_dart: ^0.2.0 # Ollama API client
  sembast: ^3.7.1 # NoSQL database
  sembast_web: ^2.4.0 # Web support for Sembast
  path_provider: ^2.1.1 # Path utilities
  path: ^1.8.3 # Path manipulation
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

### No Models Available

- **Error:** Empty model dropdown
- **Solution:** Pull at least one model: `ollama pull gemma:2b`
- Restart the app after pulling models

### Database Issues

- **Error:** "Error loading chat history"
- **Solution:** Clear browser cache and IndexedDB
- Chrome DevTools → Application → Storage → Clear site data

### Asset Loading Issues

- **Error:** "Failed to load asset"
- **Solution:** Ensure logo file exists at `assets/images/ai_chatbot_logo.jpeg`
- Run `flutter clean` and `flutter pub get`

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

- [ ] Export chat history to PDF/Text
- [ ] Search within conversations
- [ ] Markdown rendering option
- [ ] Voice input support
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Chat sharing functionality
- [ ] Image generation support

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- [Ollama](https://ollama.ai) - Local AI runtime
- [Flutter](https://flutter.dev) - UI framework
- [Sembast](https://pub.dev/packages/sembast) - NoSQL database
- [Material Design](https://material.io) - Design system

## 📧 Contact

For questions or support, please open an issue on GitHub.

---

**Made with ❤️ using Flutter and Ollama**
