# TwinkleTome Development Task List

After reviewing the TwinkleTome PRD, I'll create a comprehensive task list that guides you through building this magical bedtime story app. Since you're new to Mac development, I've included technical details and broken down complex tasks into smaller, manageable steps.

## Tasks

- [X] 1.0 Set up macOS Project and Basic Structure
  - [X] 1.1 Create new macOS app in Xcode (File → New → Project → macOS → App, use SwiftUI interface)
  - [X] 1.2 Set minimum deployment target to macOS 13.0 (Ventura) in project settings
  - [X] 1.3 Create folder structure: Views/, Models/, ViewModels/, Services/, Resources/
  - [X] 1.4 Add app icon and set up Info.plist with app name "TwinkleTome"
  - [X] 1.5 Create ContentView.swift as main container with NavigationView

- [X] 2.0 Design Data Models and Core Structures
  - [X] 2.1 Create StoryTheme enum with cases (mouse, fox, dragon, unicorn, robot, bear)
  - [X] 2.2 Create Moral enum with cases (kindness, bravery, honesty, friendship, sharing, none)
  - [X] 2.3 Create Story model struct with properties: id (UUID), title, content, theme, childName, moral, createdDate
  - [X] 2.4 Create StoryRequest model for LLM input parameters
  - [X] 2.5 Add Codable conformance to Story model for JSON serialization

- [X] 3.0 Implement Theme Selection Grid UI
  - [X] 3.1 Create ThemeSelectionView.swift with LazyVGrid for 2-column layout
  - [X] 3.2 Create ThemeTileView component with Image, Text, and RoundedRectangle background
  - [X] 3.3 Add @State property for selectedTheme in ThemeSelectionView
  - [X] 3.4 Implement tile selection with .scaleEffect() modifier for press animation
  - [X] 3.5 Add theme images to Assets.xcassets (create colorful illustrations for each theme)
  - [X] 3.6 Apply gradient backgrounds and shadow effects to tiles using .background() and .shadow()

- [X] 4.0 Build Personalization Form UI
  - [X] 4.1 Create PersonalizationView.swift with VStack layout
  - [X] 4.2 Add TextField for child's name with .textFieldStyle(RoundedBorderTextFieldStyle())
  - [X] 4.3 Create custom Picker for moral selection with icon display
  - [X] 4.4 Design moral icons (heart for kindness, shield for bravery, etc.) in SF Symbols or custom
  - [X] 4.5 Add "Create My Story" button with .buttonStyle() for pulsing animation
  - [X] 4.6 Implement form validation to enable button only when theme is selected

- [X] 5.0 Integrate Local LLM for Story Generation
  - [X] 5.1 Set up LLM Service (OllamaLLMService.swift)- configure to use ollama running on local machine with "gemma3n" as the LLM. Make sure model name is a variable, so that it can be swapped at a later date.
  - [X] 5.2 Define protocols to be used with LLM, so that the chosen LLM implementation can be swapped for another implementation (for example, move to MLX once MLX starts supporting this model) in the future when needed
  - [X] 5.3 Add a "heartbeat" test case to validate LLM model can be laoded and that it is responding to prompts 
  - [X] 5.4 Create function for generating story with LLM (generateStory() 
  - [X] 5.5 Implement prompt engineering in generateStory() method with theme/name/moral parameters
  - [X] 5.6 Add error handling for LLM failures with fallback messages

- [X] 6.0 Create Story Display View
  - [X] 6.1 Create StoryDisplayView.swift with ScrollView for story content
  - [X] 6.2 Design parchment paper background using Image or custom Shape
  - [X] 6.3 Apply custom font (e.g., "Noteworthy", "Chalkduster") to story text
  - [X] 6.4 Add glowing border effect using .overlay() with RoundedRectangle
  - [X] 6.5 Create StarButton component for favoriting with .rotationEffect() animation
  - [X] 6.6 Implement "Save Story" button with confirmation feedback

- [ ] 7.0 Implement Story Saving and Loading
  - [X] 7.1 Create FileManagerService.swift for handling file operations
  - [X] 7.2 Define app's Documents directory path using FileManager.default.urls()
  - [X] 7.3 Implement saveStory() method to write Story as JSON to Documents folder
  - [X] 7.4 Create loadAllStories() method to read all JSON files from Documents
  - [X] 7.5 Add error handling for file permissions and disk space issues
  - [X] 7.6 Implement deleteStory() method for story management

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
- `Models/StoryThemes.swift` - Theme enumeration
- `Models/Morals.swift` - Moral enumeration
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
