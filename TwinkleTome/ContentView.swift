//
//  ContentView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/30/25.
//

import SwiftUI

struct ContentView: View {
    @State private var navigationPath = NavigationPath()
    @State private var currentGeneratedStory: Story? = nil
    @State private var currentLoadingTheme: StoryTheme? = nil
    @State private var currentLoadingChildName: String? = nil
    private let storyStorage = StoryStorageService.shared
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeSelectionView(
                navigationPath: $navigationPath, 
                currentGeneratedStory: $currentGeneratedStory,
                currentLoadingTheme: $currentLoadingTheme,
                currentLoadingChildName: $currentLoadingChildName
            )
                .navigationTitle("TwinkleTome")
                .navigationDestination(for: String.self) { destination in
                    let _ = print("DEBUG: NavigationDestination called with: \(destination), currentGeneratedStory exists: \(currentGeneratedStory != nil)")
                    
                    Group {
                        if destination == "savedStories" {
                SavedStoriesView(navigationPath: $navigationPath)
                    .frame(minWidth: 700, minHeight: 800)
                    .transition(.opacity.combined(with: .scale))
            } else if destination.hasPrefix("savedStory:") {
                let storyId = String(destination.dropFirst("savedStory:".count))
                SavedStoryDetailView(storyId: storyId, navigationPath: $navigationPath)
                    .frame(minWidth: 700, minHeight: 800)
                    .transition(.opacity.combined(with: .scale))
            } else if destination == "loading" {
                LoadingView(
                    theme: currentLoadingTheme ?? .unicorn,  // Default to unicorn theme if nil
                    childName: currentLoadingChildName
                )
                .frame(minWidth: 700, minHeight: 800)
                .transition(.opacity.combined(with: .scale))
                .onAppear {
                    let displayTheme = currentLoadingTheme ?? .unicorn
                    print("DEBUG: LoadingView appearing with theme: \(displayTheme)")
                    if currentLoadingTheme == nil {
                        print("DEBUG: currentLoadingTheme was nil, using default unicorn theme for animations")
                    }
                }
            } else if destination == "story" {
                if let story = currentGeneratedStory {
                    StoryDisplayView(story: story, navigationPath: $navigationPath)
                        .frame(minWidth: 700, minHeight: 800)
                        .navigationBarBackButtonHidden(true)
                        .transition(.opacity.combined(with: .scale))
                        .onAppear {
                            print("DEBUG: Displaying story: \(story.displayTitle)")
                        }
                } else {
                    VStack(spacing: 20) {
                        Text("Story not available")
                            .font(.headline)
                            .foregroundColor(.red)
                        
                        Button("Go Back") {
                            navigationPath.removeLast(navigationPath.count)
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                        print("DEBUG: No currentGeneratedStory available when navigating to story")
                    }
                }
            }
                    }
                    .animation(.easeInOut(duration: 0.8), value: navigationPath.count)
        }
        }
        .onAppear {
            Task {
                await storyStorage.loadAllStories()
            }
            setupNotificationObservers()
        }
        .onDisappear {
            removeNotificationObservers()
        }
    }
    
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: .showSavedStories,
            object: nil,
            queue: .main
        ) { _ in
            // Refresh saved stories before navigating
            Task {
                await storyStorage.refreshStories()
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        navigationPath.removeLast(navigationPath.count)
                        navigationPath.append("savedStories")
                    }
                }
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .newStory,
            object: nil,
            queue: .main
        ) { _ in
            // Clear navigation path to go to theme selection with animation
            withAnimation(.easeInOut(duration: 0.8)) {
                navigationPath.removeLast(navigationPath.count)
            }
        }
    }
    
    private func removeNotificationObservers() {
        NotificationCenter.default.removeObserver(self, name: .showSavedStories, object: nil)
        NotificationCenter.default.removeObserver(self, name: .newStory, object: nil)
    }
}

#Preview {
    ContentView()
}
