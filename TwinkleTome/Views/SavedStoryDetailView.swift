//
//  SavedStoryDetailView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import SwiftUI

struct SavedStoryDetailView: View {
    let storyId: String
    @Binding var navigationPath: NavigationPath
    
    @State private var story: Story? = nil
    @State private var isLoading: Bool = true
    @State private var errorMessage: String? = nil
    
    private let storyStorage = StoryStorageService.shared
    
    var body: some View {
        Group {
            if isLoading {
                loadingView
            } else if let story = story {
                StoryDisplayView(story: story, navigationPath: $navigationPath)
                    .navigationBarBackButtonHidden(true)
            } else {
                errorView
            }
        }
        .onAppear {
            Task {
                await loadStory()
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(2.0)
            
            Text("✨ Loading Story ✨")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.black.opacity(0.9), .purple.opacity(0.4)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private var errorView: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Story not found")
                .font(.headline)
                .foregroundColor(.white)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            Text("Story ID: \(storyId)")
                .font(.caption)
                .foregroundColor(.gray)
                .textSelection(.enabled)
            
            Text("Available stories: \(storyStorage.savedStories.count)")
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack(spacing: 16) {
                Button("Go Back") {
                    navigationPath.removeLast()
                }
                .padding()
                .background(Color.gray)
                .foregroundColor(.white)
                .cornerRadius(8)
                
                Button("Refresh and Retry") {
                    Task {
                        await loadStory()
                    }
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.black.opacity(0.9), .red.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    @MainActor
    private func loadStory() async {
        isLoading = true
        errorMessage = nil
        
        // Ensure stories are loaded first
        await storyStorage.loadAllStories()
        
        // Try to find the story by ID
        guard let storyIdUUID = UUID(uuidString: storyId) else {
            errorMessage = "Invalid story ID format"
            isLoading = false
            return
        }
        
        if let foundStory = storyStorage.getStory(withId: storyIdUUID) {
            print("DEBUG: Successfully found story: \(foundStory.displayTitle)")
            story = foundStory
        } else {
            print("DEBUG: Story not found with ID: \(storyId)")
            print("DEBUG: Available stories:")
            for availableStory in storyStorage.savedStories {
                print("DEBUG: - \(availableStory.id.uuidString): \(availableStory.displayTitle)")
            }
            errorMessage = "The requested story could not be found in your collection."
        }
        
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        SavedStoryDetailView(
            storyId: "12345678-1234-1234-1234-123456789012",
            navigationPath: .constant(NavigationPath())
        )
    }
}