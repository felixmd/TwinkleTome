//
//  StoryGenerationViewModel.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

@MainActor
@Observable
class StoryGenerationViewModel {
    var isGenerating = false
    var generatedStory: Story? = nil
    var errorMessage: String? = nil
    
    private let llmService: LLMService
    
    init(llmService: LLMService = OllamaLLMService()) {
        self.llmService = llmService
    }
    
    func generateStory(theme: StoryTheme, childName: String?, moral: Moral) async {
        guard !isGenerating else { return }
        
        isGenerating = true
        errorMessage = nil
        generatedStory = nil
        
        do {
            let storyRequest = StoryRequest(
                theme: theme,
                childName: childName?.isEmpty == true ? nil : childName,
                moral: moral
            )
            
            let storyContent = try await llmService.generateStory(request: storyRequest)
            
            // Create the story object
            let story = Story(
                title: theme.displayName,
                content: storyContent,
                theme: theme,
                childName: childName?.isEmpty == true ? nil : childName,
                moral: moral
            )
            
            generatedStory = story
        } catch {
            errorMessage = "Failed to generate story: \(error.localizedDescription)"
        }
        
        isGenerating = false
    }
    
    func reset() {
        isGenerating = false
        generatedStory = nil
        errorMessage = nil
    }
}