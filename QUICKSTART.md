# 🚀 Quick Start Guide

## Prerequisites Setup

### 1. Install Ollama

**Windows:**

- Download from [ollama.ai](https://ollama.ai)
- Run the installer
- Ollama will run automatically

**macOS/Linux:**

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

### 2. Download an AI Model

Open terminal/command prompt and run:

```bash
# Recommended starter model (smaller, faster)
ollama pull gemma:2b

# Or try other models:
ollama pull llama2
ollama pull mistral
ollama pull codellama
```

To see all available models:

```bash
ollama list
```

### 3. Start Ollama Server

```bash
ollama serve
```

**Note:** On Windows, Ollama usually starts automatically. You can verify it's running by opening `http://localhost:11434` in your browser - you should see "Ollama is running".

## Running the App

### First Time Setup

1. **Open the project in your IDE**

   ```bash
   cd h:\IUT+PROJECTS\Local_AI_Chatbot
   ```

2. **Install Flutter dependencies**

   ```bash
   flutter pub get
   ```

3. **Check your Flutter installation**

   ```bash
   flutter doctor
   ```

4. **Run the app**

   ```bash
   # For web
   flutter run -d chrome

   # For Windows
   flutter run -d windows

   # For Android (with device/emulator connected)
   flutter run -d android
   ```

## Using the App

### First Launch

1. **Splash Screen** - You'll see the app logo for 3 seconds
2. **Onboarding** - First time users see a quick introduction (auto-advances)
3. **Main Chat** - You're ready to start chatting!

### Basic Usage

1. **Type your message** in the text field at the bottom
2. **Press Enter** or click the send button (➤)
3. **Watch the response** stream in real-time
4. **Continue the conversation** - the AI remembers previous messages!

### Switching Models

1. Click the **Model** dropdown in the toolbar
2. Select a different model
3. Continue chatting with the new model

### Managing Chats

#### Create New Chat

- Tap the **☰** menu icon (top left)
- Tap **"New Chat"**

#### Switch Between Chats

- Open the drawer (**☰** menu)
- Tap any previous chat to load it

#### Delete a Chat

- Open the drawer
- Tap the **trash icon** (🗑️) next to the chat
- Confirm deletion

#### Search Chats

- Open the drawer
- Type in the search bar
- Results filter in real-time

### Advanced Features

#### Voice Input (Mobile/Desktop only)

1. Tap the **microphone icon** (🎤)
2. Speak your message
3. Tap the mic again to stop
4. Review and edit if needed
5. Send!

#### Regenerate Response

- Click the **replay icon** (🔄) in the toolbar
- The last AI response will be deleted and regenerated

#### Export Chat

- Click the **download icon** (📥) in the toolbar
- Choose how to share (email, save to file, etc.)

#### Copy AI Messages

- Find any AI message
- Click the small **copy icon** next to the timestamp
- Message copied to clipboard!

## Troubleshooting

### "Error: Make sure Ollama is running!"

**Solution:**

1. Open a terminal/command prompt
2. Run: `ollama serve`
3. Wait for "Listening on..." message
4. Try sending a message again

### No models in dropdown / "gemma:2b" only

**Solution:**

1. Pull more models: `ollama pull llama2`
2. Click the **refresh icon** (🔄) in the app toolbar
3. New models should appear

### Voice input not working

**Common causes:**

- Not available on web platform (use mobile/desktop)
- Microphone permissions not granted
- No microphone connected

**Solution:**

1. Check device settings for microphone permissions
2. Grant permissions to the app
3. Restart the app

### App won't connect on first launch

**Solution:**

1. Make sure Ollama is running: `ollama serve`
2. Check that `http://localhost:11434` is accessible
3. Restart the app
4. Try refreshing models

### Slow responses

**Possible causes:**

- Large model on slower hardware
- Long conversation history

**Solutions:**

1. Try a smaller model (gemma:2b is fastest)
2. Start a new chat for shorter context
3. Close other applications

### Database errors / crashes

**Solution:**

1. Clear app data (will delete chat history!)
2. Restart the app
3. If persists, reinstall the app

## Tips for Best Results

### 1. Ask Clear Questions

❌ "tell me stuff"
✅ "Explain what quantum computing is in simple terms"

### 2. Use Context

✅ First message: "What is Python?"
✅ Follow-up: "Show me a hello world example"
✅ Follow-up: "How do I run that code?"

### 3. Try Different Models

- **gemma:2b** - Fastest, good for general chat
- **llama2** - Balanced, good all-arounder
- **mistral** - Great for reasoning
- **codellama** - Best for programming

### 4. Regenerate for Better Answers

If the AI gives a poor response, use the regenerate button (🔄) to try again!

### 5. Export Important Conversations

Before clearing a chat, export it to save valuable information

## Performance Tips

### For Faster Responses:

1. Use smaller models (gemma:2b, phi)
2. Start new chats regularly
3. Close other applications
4. Use SSD storage for Ollama models

### For Better Quality:

1. Use larger models (llama2, mistral)
2. Provide more context
3. Ask follow-up questions
4. Regenerate if needed

## Keyboard Shortcuts

- **Enter** - Send message
- **Ctrl/Cmd + Enter** - New line in message (if multiline enabled)

## Getting Help

### Resources:

- **Ollama Docs**: [ollama.ai/docs](https://ollama.ai/docs)
- **Flutter Docs**: [flutter.dev](https://flutter.dev)
- **Project Issues**: GitHub Issues page

### Common Questions:

**Q: Is my data sent to the cloud?**
A: No! Everything runs locally on your machine.

**Q: Can I use this offline?**
A: Yes! Once Ollama and models are installed, no internet needed.

**Q: How much space do models take?**
A: Varies - gemma:2b (~1.7GB), llama2 (~3.8GB), mistral (~4.1GB)

**Q: Can I use multiple models at once?**
A: Not yet, but it's on the roadmap!

**Q: Where is my data stored?**
A: In your app's local documents directory (varies by platform)

---

Happy chatting! 🎉
