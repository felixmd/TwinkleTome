//
//  StoryStorageService.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import Foundation
import SwiftUI

@Observable
class StoryStorageService {
    static let shared = StoryStorageService()
    
    private(set) var savedStories: [Story] = []
    private(set) var isLoading: Bool = false
    private(set) var errorMessage: String? = nil
    
    private let fileManager = FileManagerService()
    
    private init() {}
    
    @MainActor
    func loadAllStories() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            print("DEBUG: StoryStorageService loading stories...")
            let stories = try await fileManager.loadAllStories()
            print("DEBUG: StoryStorageService loaded \(stories.count) stories")
            for story in stories {
                print("DEBUG: Story ID: \(story.id.uuidString), Title: \(story.displayTitle)")
            }
            
            self.savedStories = stories
            self.isLoading = false
        } catch {
            print("ERROR: StoryStorageService failed to load stories: \(error)")
            self.errorMessage = "Failed to load stories: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    @MainActor
    func refreshStories() async {
        await loadAllStories()
    }
    
    @MainActor
    func saveStory(_ story: Story) async {
        do {
            try await fileManager.saveStory(story)
            // Refresh the stories list to include the new story
            await loadAllStories()
        } catch {
            self.errorMessage = "Failed to save story: \(error.localizedDescription)"
        }
    }
    
    @MainActor
    func deleteStory(withId id: UUID) async {
        do {
            try await fileManager.deleteStory(withId: id)
            // Remove from local array immediately for smooth UI
            savedStories.removeAll { $0.id == id }
        } catch {
            self.errorMessage = "Failed to delete story: \(error.localizedDescription)"
            // Refresh to restore the story if deletion failed
            await loadAllStories()
        }
    }
    
    func getStory(withId id: UUID) -> Story? {
        return savedStories.first { $0.id == id }
    }
    
    @MainActor
    func clearError() {
        errorMessage = nil
    }
}