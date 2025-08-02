//
//  TranslationViewModel.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import Foundation

@MainActor
@Observable
class TranslationViewModel {
    var isTranslating = false
    var translatedContent: String? = nil
    var currentLanguage: TranslationLanguage? = nil
    var targetLanguage: TranslationLanguage? = nil
    var errorMessage: String? = nil
    
    private let llmService: LLMService
    
    init(llmService: LLMService = OllamaLLMService()) {
        self.llmService = llmService
    }
    
    func translateStory(_ content: String, to language: TranslationLanguage) async {
        guard !isTranslating else { return }
        
        isTranslating = true
        targetLanguage = language
        errorMessage = nil
        
        do {
            let translated = try await llmService.translateStory(content, to: language)
            translatedContent = translated
            currentLanguage = language
            targetLanguage = nil
        } catch {
            errorMessage = "Failed to translate story: \(error.localizedDescription)"
            targetLanguage = nil
        }
        
        isTranslating = false
    }
    
    func clearTranslation() {
        translatedContent = nil
        currentLanguage = nil
        targetLanguage = nil
        errorMessage = nil
    }
    
    func reset() {
        isTranslating = false
        translatedContent = nil
        currentLanguage = nil
        targetLanguage = nil
        errorMessage = nil
    }
}