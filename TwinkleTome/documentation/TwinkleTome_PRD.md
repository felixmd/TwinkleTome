# Product Requirements Document (PRD): TwinkleTome Bedtime Story Creator

## 1. Introduction/Overview
**TwinkleTome** is a macOS app that helps parents and caregivers create personalized, kid-friendly bedtime stories without needing an internet connection. Using a local Large Language Model (LLM), the app generates unique stories based on themes like "Story of a Fox" or "Magic Forest Adventure," with options to add a child's name and a moral like "kindness." Instead of a chat interface, it uses a tile grid for selecting story themes and displays stories in a storybook-style layout with animations. Users can save their favorite stories to view later. The app solves the problem of parents struggling to come up with new bedtime stories, offering a quick, fun, and offline solution for a hackathon demo.

## 2. Goals
- Let users generate short, engaging bedtime stories based on chosen themes and personal touches.
- Create a simple, playful interface that’s easy to use and looks magical for kids and parents.
- Allow saving and re-reading favorite stories without issues.
- Make sure everything works offline using a local LLM.
- Build a working, polished prototype for the hackathon that impresses judges.

## 3. User Stories
- As a parent, I want to pick a theme like "Story of a Mouse" so I can get a new bedtime story fast for tonight.
- As a caregiver, I want to add my child’s name and a moral like "bravery" so the story feels special and teaches something.
- As a user, I want to save stories I like so I can read them again later without making a new one.
- As a parent, I want the app to look fun and magical so my child enjoys the experience too.

## 4. Functional Requirements
1. **Story Theme Selection**  
   - Show a grid of 4–6 tiles with themes (e.g., "Story of a Mouse," "Story of a Fox").  
   - Each tile must have a colorful picture and light up or bounce when clicked.  
   - Themes must be built into the app so they work offline.

2. **Personalization Options**  
   - Include a spot to type the child’s name (e.g., "Sophie" or leave blank).  
   - Add a dropdown with morals (e.g., "Kindness," "Bravery," or none) and small icons (like a heart for kindness).  
   - Add a "Create My Story" button that pulses or glows when clicked to start making the story.

3. **Story Generation**  
   - Use the local LLM to write a short story (100–200 words) based on the theme and personal details.  
   - The story must make sense, be safe for kids, and use the name and moral if entered.

4. **Story Display**  
   - Show the story on a page that looks like old paper with glowing edges and twinkling star animations.  
   - Use a big, fun font that’s easy to read.  
   - Add a star button to "like" the story, which twinkles when clicked.

5. **Story Saving and Retrieval**  
   - Add a "Save Story" button on the story page to keep it.  
   - Save stories as simple files with the story text, title, theme, and date.  
   - Show a "Saved Stories" list with story titles and dates, letting users click to read them again in the storybook style.

6. **Offline Functionality**  
   - Ensure all parts (themes, story making, saving) work without internet, using only the local LLM and app files.

## 5. Design Considerations
- **Look and Feel**: Make it magical with a starry night background, rounded playful fonts, and soft colors.  
- **Tile Grid**: Bright, kid-friendly pictures on tiles that glow or move when picked.  
- **Story Page**: Looks like a real book with parchment pages, glowing borders, and stars that twinkle.  
- **Saved Stories**: A simple list with star icons next to titles, keeping the magical theme.

## 6. Technical Considerations
- **Platform**: Build for macOS (Ventura or later) using SwiftUI for the interface.  
- **Story Generator**: Use a small, local LLM that runs on the Mac to create stories.  
- **Saving Stories**: Use FileManager to store stories as JSON files (e.g., with text, title, theme, date).  
- **Animations**: Use SwiftUI to add smooth effects like glowing tiles and twinkling stars.  
- **Speed**: Keep it fast and simple for the hackathon—focus on working features, not extras.

## 7. Success Metrics
- Stories make sense and include the user’s name and moral when added.  
- Users can save stories and open them again without problems.  
- The app looks fun and is easy to use, based on hackathon feedback.  
- Everything works offline with no crashes or slow spots.  
- The app is ready to show off by the hackathon deadline.