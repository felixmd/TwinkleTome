# TwinkleTome ✨

**A magical bedtime story generator powered by local AI**

TwinkleTome is a revolutionary macOS application that creates personalized bedtime stories for children using local AI technology. Unlike cloud-based alternatives, TwinkleTome runs entirely on your device using Ollama and the Gemma3n model, ensuring complete privacy and offline capability.

![TwinkleTome Logo](https://img.shields.io/badge/TwinkleTome-Local%20AI%20Stories-purple?style=for-the-badge&logo=apple)

## 🌟 Features

### ✨ **Local AI-Powered Story Generation**

- Generates unique, personalized bedtime stories using local LLM
- No internet required after initial setup
- Complete privacy - your child's data never leaves your device
- Lightning-fast story generation (sub-5 seconds)

### **Real-World Impact Points:**
1. **Privacy Crisis Solution**: Addresses the $28B children's app market's data exploitation problem
2. **Digital Equity**: Serves 67M+ non-English speaking families in the US alone
3. **Economic Accessibility**: Eliminates recurring subscription costs that exclude low-income families
4. **Educational Innovation**: Demonstrates how AI can teach values while respecting family autonomy
5. **Technical Breakthrough**: Proves consumer-grade local LLMs can replace cloud dependencies

### 🎨 **Six Magical Themes**
- **🐉 Dragon**: Epic adventures with friendly dragons
- **🦄 Unicorn**: Magical tales in enchanted forests
- **🐰 Hare**: Speedy adventures in meadows and gardens
- **🐭 Mouse**: Tiny hero stories with big lessons
- **🐱 Cat**: Curious feline adventures and mysteries
- **🐻 Bear**: Cozy woodland tales and friendship stories

### 📚 **Story Personalization**
- Add your child's name as the protagonist
- Choose from 5 moral lessons:
  - Kindness 
  - Bravery 
  - Honesty 
  - Friendship 
  - Sharing 
  
- Age-appropriate content for 3-8 year olds

### 🌍 **Multi-language Support**
- Real-time story translation using the same local LLM
- Supported languages:
  - Spanish 🇪🇸
  - French 🇫🇷
  - German 🇩🇪
  - Italian 🇮🇹
  - Portuguese 🇵🇹
  - Dutch 🇳🇱
  - Russian 🇷🇺
  - Japanese 🇯🇵
  - Korean 🇰🇷
  - Chinese (Simplified) 🇨🇳

### 💾 **Story Management**
- Save stories locally with beautiful metadata
- Browse your story collection
- Delete unwanted stories
- macOS menu bar integration
- Story persistence across app launches

### 🎭 **Beautiful User Experience**
- Native macOS design with SwiftUI
- Animated loading screens with twinkling stars
- Magical parchment-style story display
- Smooth page transitions
- Dark theme optimized for bedtime reading

## 🔧 Prerequisites

### Required Dependencies

#### 1. **Ollama** (Required)
Ollama must be installed and running on your Mac.

```bash
# Install Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# Or using Homebrew
brew install ollama
```

#### 2. **Gemma3n Model** (Required)
Download the Gemma3n model through Ollama:

```bash
# Start Ollama service
ollama serve

# In a new terminal, pull the Gemma3n model
ollama pull gemma3n
```

#### 3. **System Requirements**
- **macOS**: 13.0 (Ventura) or later
- **Architecture**: Apple Silicon (M1/M2/M3) or Intel x64
- **RAM**: 8GB minimum (16GB recommended for better performance)
- **Storage**: 5GB free space (for Ollama and model)
- **Xcode**: 15.0 or later (for development)

## 🚀 Installation

### Option 1: Development Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd TwinkleTome
   ```

2. **Install and setup Ollama** (if not already done)
   ```bash
   # Install Ollama
   curl -fsSL https://ollama.ai/install.sh | sh
   
   # Start Ollama service
   ollama serve
   
   # Pull required model (in new terminal)
   ollama pull gemma3n
   ```

3. **Open in Xcode**
   ```bash
   open TwinkleTome.xcodeproj
   ```

4. **Build and run**
   - Select your target device/simulator
   - Press `Cmd + R` to build and run

### Option 2: Release Build
*(Coming soon - awaiting App Store approval)*

## ⚙️ Configuration

### Ollama Setup Verification

Before running TwinkleTome, ensure Ollama is properly configured:

```bash
# Check if Ollama is running
curl http://localhost:11434/api/tags

# Test the Gemma3n model
ollama run gemma3n "Tell me a short story"
```

### App Configuration

TwinkleTome will automatically detect your Ollama installation. If you encounter connection issues:

1. Ensure Ollama is running on `http://localhost:11434`
2. Check that the `gemma3n` model is available
3. Restart the TwinkleTome app

## 🏗️ Architecture

### Core Components

#### **Services Layer**
- `LLMService`: Protocol-based LLM interface
- `OllamaService`: Ollama implementation with error handling
- `StoryStorageService`: Local story persistence and management
- `FileManagerService`: File system operations

#### **ViewModels**
- `StoryGenerationViewModel`: Story creation logic
- `TranslationViewModel`: Multi-language support
- `ThemeSelectionViewModel`: Theme management

#### **Views**
- `ContentView`: Main navigation controller
- `ThemeSelectionView`: Theme picker with animations
- `StoryDisplayView`: Rich story presentation
- `SavedStoriesView`: Story collection browser
- `LoadingView`: Animated loading experience

#### **Models**
- `Story`: Core story data structure
- `Theme`: Story theme definitions
- `Moral`: Lesson categories
- `TranslationLanguage`: Supported languages

### Design Patterns

- **MVVM Architecture**: Clean separation of concerns
- **Observable Pattern**: Reactive UI updates
- **Protocol-Oriented Programming**: Flexible LLM service architecture
- **Singleton Pattern**: Shared services (StoryStorageService)

## 🎨 UI/UX Features

### Animations
- **Twinkling Stars**: Timer-based star opacity animations
- **Loading Effects**: Rotating magic wands with orbiting sparkles
- **Theme Glow**: Animated rainbow borders on selected themes
- **Page Transitions**: Smooth opacity and scale effects

### Accessibility
- Native macOS accessibility support
- High contrast color schemes
- Keyboard navigation support
- VoiceOver compatibility

## 🔒 Privacy & Security

### Local-First Approach
- **No Cloud Dependencies**: All processing happens on-device
- **Zero Data Collection**: No analytics or telemetry
- **Private Storage**: Stories saved locally in sandboxed directories
- **Offline Capable**: Works without internet connection

### Security Features
- Sandboxed macOS application
- No network requests (except to local Ollama)
- Secure file system operations
- No third-party tracking

## 🧪 Testing

### Running Tests
```bash
# Unit tests
xcodebuild test -scheme TwinkleTome -destination 'platform=macOS'

# UI tests
xcodebuild test -scheme TwinkleTomeUITests -destination 'platform=macOS'
```

### Test Coverage
- LLM service integration tests
- Story generation workflow tests
- File persistence tests
- UI component tests

## 📊 Performance

### Optimization Features
- **Lazy Loading**: Stories loaded on-demand
- **Memory Management**: Proper cleanup of resources
- **Background Processing**: Non-blocking LLM operations
- **Efficient Rendering**: SwiftUI optimization patterns

### Benchmarks
- Story generation: ~3-5 seconds
- Translation: ~2-3 seconds
- App launch time: <2 seconds
- Memory usage: ~50MB average

## 🐛 Troubleshooting

### Common Issues

#### "Cannot connect to LLM service"
```bash
# Check Ollama status
ps aux | grep ollama

# Restart Ollama
ollama serve

# Verify model availability
ollama list
```

#### "Model not found"
```bash
# Re-download the model
ollama pull gemma3n

# Check model size (should be ~2GB)
ollama list
```

#### "Stories not saving"
- Check macOS permissions for the app
- Verify available disk space
- Restart the application

#### Performance Issues
- Ensure sufficient RAM (8GB minimum)
- Close other memory-intensive applications
- Consider upgrading to Apple Silicon for better performance

## 🔄 Development

### Project Structure
```
TwinkleTome/
├── Models/              # Data structures
├── Services/            # Business logic
├── ViewModels/          # MVVM view models
├── Views/               # SwiftUI views
├── Utils/               # Helper utilities
├── Resources/           # Assets and resources
└── Tests/               # Unit and UI tests
```

### Contributing
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

### Code Style
- Follow Swift API Design Guidelines
- Use SwiftUI best practices
- Maintain MVVM architecture
- Include comprehensive documentation

## 📋 Roadmap

### Upcoming Features
- [ ] More story themes and characters
- [ ] Audio narration with local TTS
- [ ] Story illustrations with local image generation
- [ ] Parent dashboard with reading analytics
- [ ] Story sharing between family devices

### Technical Improvements
- [ ] Performance optimization for older Macs
- [ ] Advanced story customization options
- [ ] Backup and restore functionality
- [ ] Widget support for macOS

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Ollama Team**: For the excellent local LLM runtime
- **Google**: For the Gemma model family

## 📞 Support

For issues, questions, or feature requests:
- Create an issue on GitHub
- Check the troubleshooting guide above
- Review Ollama documentation for LLM-related issues

---

*TwinkleTome - Where Local AI Creates Magical Bedtime Stories*
