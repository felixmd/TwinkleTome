# TwinkleTome Development Task List

After reviewing the TwinkleTome PRD, I'll create a comprehensive task list that guides you through building this magical bedtime story app. Since you're new to Mac development, I've included technical details and broken down complex tasks into smaller, manageable steps.

## Tasks

- [X] 1.0 Set up macOS Project and Basic Structure
  - [X] 1.1 Create new macOS app in Xcode (File → New → Project → macOS → App, use SwiftUI interface)
  - [X] 1.2 Set minimum deployment target to macOS 13.0 (Ventura) in project settings
  - [X] 1.3 Create folder structure: Views/, Models/, ViewModels/, Services/, Resources/
  - [X] 1.4 Add app icon and set up Info.plist with app name "TwinkleTome"
  - [X] 1.5 Create ContentView.swift as main container with NavigationView

- [ ] 2.0 Design Data Models and Core Structures
  - [ ] 2.1 Create StoryTheme enum with cases (mouse, fox, dragon, unicorn, robot, magicForest)
  - [ ] 2.2 Create Moral enum with cases (kindness, bravery, honesty, friendship, sharing, none)
  - [ ] 2.3 Create Story model struct with properties: id (UUID), title, content, theme, childName, moral, createdDate
  - [ ] 2.4 Create StoryRequest model for LLM input parameters
  - [ ] 2.5 Add Codable conformance to Story model for JSON serialization

- [ ] 3.0 Implement Theme Selection Grid UI
  - [ ] 3.1 Create ThemeSelectionView.swift with LazyVGrid for 2-column layout
  - [ ] 3.2 Create ThemeTileView component with Image, Text, and RoundedRectangle background
  - [ ] 3.3 Add @State property for selectedTheme in ThemeSelectionView
  - [ ] 3.4 Implement tile selection with .scaleEffect() modifier for press animation
  - [ ] 3.5 Add theme images to Assets.xcassets (create colorful illustrations for each theme)
  - [ ] 3.6 Apply gradient backgrounds and shadow effects to tiles using .background() and .shadow()

- [ ] 4.0 Build Personalization Form UI
  - [ ] 4.1 Create PersonalizationView.swift with VStack layout
  - [ ] 4.2 Add TextField for child's name with .textFieldStyle(RoundedBorderTextFieldStyle())
  - [ ] 4.3 Create custom Picker for moral selection with icon display
  - [ ] 4.4 Design moral icons (heart for kindness, shield for bravery, etc.) in SF Symbols or custom
  - [ ] 4.5 Add "Create My Story" button with .buttonStyle() for pulsing animation
  - [ ] 4.6 Implement form validation to enable button only when theme is selected

- [ ] 5.0 Integrate Local LLM for Story Generation
  - [ ] 5.1 Research and select appropriate local LLM framework (e.g., LLaMA.cpp, CoreML models)
  - [ ] 5.2 Add LLM framework to project via Swift Package Manager or manual integration
  - [ ] 5.3 Create LLMService.swift class with story generation method
  - [ ] 5.4 Download and bundle small LLM model file (e.g., 1-2GB model) with app
  - [ ] 5.5 Implement prompt engineering in generateStory() method with theme/name/moral parameters
  - [ ] 5.6 Add error handling for LLM failures with fallback messages

- [ ] 6.0 Create Story Display View
  - [ ] 6.1 Create StoryDisplayView.swift with ScrollView for story content
  - [ ] 6.2 Design parchment paper background using Image or custom Shape
  - [ ] 6.3 Apply custom font (e.g., "Noteworthy", "Chalkduster") to story text
  - [ ] 6.4 Add glowing border effect using .overlay() with RoundedRectangle
  - [ ] 6.5 Create StarButton component for favoriting with .rotationEffect() animation
  - [ ] 6.6 Implement "Save Story" button with confirmation feedback

- [ ] 7.0 Implement Story Saving and Loading
  - [ ] 7.1 Create FileManagerService.swift for handling file operations
  - [ ] 7.2 Define app's Documents directory path using FileManager.default.urls()
  - [ ] 7.3 Implement saveStory() method to write Story as JSON to Documents folder
  - [ ] 7.4 Create loadAllStories() method to read all JSON files from Documents
  - [ ] 7.5 Add error handling for file permissions and disk space issues
  - [ ] 7.6 Implement deleteStory() method for story management

- [ ] 8.0 Build Saved Stories List View
  - [ ] 8.1 Create SavedStoriesView.swift with List or LazyVStack
  - [ ] 8.2 Design StoryRowView component showing title, date, and star icon
  - [ ] 8.3 Implement NavigationLink to open saved stories in StoryDisplayView
  - [ ] 8.4 Add .onDelete() modifier for swipe-to-delete functionality
  - [ ] 8.5 Create empty state view when no stories are saved
  - [ ] 8.6 Add pull-to-refresh using .refreshable() modifier

- [ ] 9.0 Add Magical Animations and Visual Effects
  - [ ] 9.1 Create starry night background using SpriteKit or custom SwiftUI shapes
  - [ ] 9.2 Implement twinkling star animation using Timer and .opacity() transitions
  - [ ] 9.3 Add tile glow effect using .shadow() with animated color
  - [ ] 9.4 Create page turn transition between views using .transition()
  - [ ] 9.5 Implement button pulse animation using .scaleEffect() with repeating animation
  - [ ] 9.6 Add particle effects for story generation using CAEmitterLayer or SwiftUI

- [ ] 10.0 Implement App Navigation and State Management
  - [ ] 10.1 Create AppViewModel.swift as @MainActor @Observable class
  - [ ] 10.2 Define navigation enum for view states (home, personalization, generating, display, saved)
  - [ ] 10.3 Implement navigation flow using NavigationStack (iOS 16+/macOS 13+)
  - [ ] 10.4 Add loading state management during story generation
  - [ ] 10.5 Create LoadingView with animated progress indicator
  - [ ] 10.6 Handle navigation edge cases and back button behavior

- [ ] 11.0 Polish and Final Touches
  - [ ] 11.1 Add app menu bar items for macOS (File → Save Story, Edit → Preferences)
  - [ ] 11.2 Implement keyboard shortcuts (Cmd+S for save, Cmd+N for new story)
  - [ ] 11.3 Add sound effects for button taps and story generation completion
  - [ ] 11.4 Create app preferences for font size and animation settings
  - [ ] 11.5 Test offline functionality by disabling network connections
  - [ ] 11.6 Optimize performance and memory usage for smooth animations

- [ ] 12.0 Testing and Hackathon Preparation
  - [ ] 12.1 Test with various story themes and personalization combinations
  - [ ] 12.2 Verify saved stories persist after app restart
  - [ ] 12.3 Create demo script showing all features in 3-5 minutes
  - [ ] 12.4 Prepare backup stories in case LLM fails during demo
  - [ ] 12.5 Package app for distribution and create README with setup instructions

## Relevant Files

- `TwinkleTomeApp.swift` - Main app entry point
- `ContentView.swift` - Root view container
- `Models/Story.swift` - Story data model
- `Models/StoryTheme.swift` - Theme enumeration
- `Models/Moral.swift` - Moral enumeration
- `Views/ThemeSelectionView.swift` - Theme grid UI
- `Views/ThemeTileView.swift` - Individual theme tile
- `Views/PersonalizationView.swift` - Name and moral input
- `Views/StoryDisplayView.swift` - Story reading view
- `Views/SavedStoriesView.swift` - Saved stories list
- `Views/LoadingView.swift` - Loading animation
- `ViewModels/AppViewModel.swift` - App state management
- `Services/LLMService.swift` - Story generation logic
- `Services/FileManagerService.swift` - Story persistence
- `Components/StarButton.swift` - Favorite button component
- `Components/StoryRowView.swift` - Saved story list item
- `Resources/Assets.xcassets` - Images and colors
- `Resources/Sounds/` - Sound effect files

## Notes

- Start with the UI components first to get a working prototype quickly
- The LLM integration is the most complex part - consider using a pre-trained model like Llama 2 7B
- Focus on core features for the hackathon; animations can be simplified if time is short
- Test on both Intel and Apple Silicon Macs for compatibility
- Keep the story generation prompt simple and child-friendly
- Consider adding sample stories as fallbacks for the demo