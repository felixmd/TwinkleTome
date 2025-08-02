//
//  MockLLMService.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

/// Mock LLM service for development and testing
class MockLLMService: LLMService {
    let modelName: String = "mock-gemma3n"
    private let shouldFail: Bool
    private let responseDelay: TimeInterval
    
    init(shouldFail: Bool = false, responseDelay: TimeInterval = 1.0) {
        self.shouldFail = shouldFail
        self.responseDelay = responseDelay
    }
    
    var isAvailable: Bool {
        get async {
            return !shouldFail
        }
    }
    
    func heartbeat() async throws -> Bool {
        if shouldFail {
            throw LLMServiceError.modelNotAvailable
        }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: UInt64(responseDelay * 1_000_000_000))
        return true
    }
    
    func generateStory(request: StoryRequest) async throws -> String {
        if shouldFail {
            throw LLMServiceError.networkError("Mock service configured to fail")
        }
        
        // Simulate story generation delay
        try await Task.sleep(nanoseconds: UInt64(responseDelay * 1_000_000_000))
        
        return generateMockStory(for: request)
    }
    
    func translateStory(_ content: String, to language: TranslationLanguage) async throws -> String {
        if shouldFail {
            throw LLMServiceError.networkError("Mock service configured to fail")
        }
        
        // Simulate translation delay
        try await Task.sleep(nanoseconds: UInt64(responseDelay * 1_000_000_000))
        
        return generateMockTranslation(content: content, language: language)
    }
    
    private func generateMockStory(for request: StoryRequest) -> String {
        let characterName = request.childName ?? "a little friend"
        let themeDescription = request.theme.description.lowercased()
        
        var story = "Once upon a time, there was \(themeDescription) who met \(characterName). "
        
        switch request.theme {
        case .mouse:
            story += "The tiny mouse showed \(characterName) that even the smallest creatures can have the biggest hearts. Together, they helped all the animals in the garden by sharing their cheese and making everyone smile."
            
        case .hare:
            story += "The swift hare taught \(characterName) the value of patience and persistence. Racing through meadows together, they discovered that slow and steady wins the race, helping a tortoise reach the finish line."
            
        case .dragon:
            story += "The gentle dragon surprised \(characterName) by breathing rainbow sparkles instead of fire. They flew through the clouds, spreading joy and colorful magic to all the villages below."
            
        case .unicorn:
            story += "The magical unicorn showed \(characterName) how to make wishes come true with kindness. They used their horn's magic to create a beautiful garden where all the forest animals could play safely."
            
        case .robot:
            story += "The helpful robot became \(characterName)'s best friend. With gears that sparkled and a heart full of care, they built a playground where all the children could laugh and play together."
            
        case .bear:
            story += "The gentle bear invited \(characterName) to share honey and stories. In their cozy forest home, they learned that the sweetest adventures come from helping others and making new friends."
        }
        
        if request.moral != .none {
            story += " Through their adventure, \(characterName) learned about \(request.moral.description.lowercased())."
        }
        
        story += " And they all lived happily ever after. The End."
        
        return story
    }
    
    private func generateMockTranslation(content: String, language: TranslationLanguage) -> String {
        let prefix = getMockTranslationPrefix(for: language)
        let suffix = getMockTranslationSuffix(for: language)
        
        // Simple mock translation - prefix + shortened content + suffix
        let shortenedContent = String(content.prefix(100)) + "..."
        
        return "\(prefix) \(shortenedContent) \(suffix)"
    }
    
    private func getMockTranslationPrefix(for language: TranslationLanguage) -> String {
        switch language {
        case .spanish:
            return "Érase una vez..."
        case .french:
            return "Il était une fois..."
        case .german:
            return "Es war einmal..."
        case .italian:
            return "C'era una volta..."
        }
    }
    
    private func getMockTranslationSuffix(for language: TranslationLanguage) -> String {
        switch language {
        case .spanish:
            return "...y vivieron felices para siempre. Fin."
        case .french:
            return "...et ils vécurent heureux pour toujours. Fin."
        case .german:
            return "...und sie lebten glücklich bis ans Ende ihrer Tage. Ende."
        case .italian:
            return "...e vissero felici e contenti. Fine."
        }
    }
}

/// LLM Service Manager to handle service selection and fallbacks
@MainActor
class LLMServiceManager: ObservableObject {
    @Published var currentService: LLMService
    @Published var isConnected: Bool = false
    @Published var lastError: LLMServiceError?
    
    private let ollamaService: OllamaLLMService
    private let mockService: MockLLMService
    
    init() {
        self.ollamaService = OllamaLLMService()
        self.mockService = MockLLMService()
        self.currentService = ollamaService
        
        // Test connection on initialization
        Task {
            await testConnection()
        }
    }
    
    func testConnection() async {
        do {
            isConnected = try await ollamaService.heartbeat()
            if isConnected {
                currentService = ollamaService
                lastError = nil
                print("✅ Connected to Ollama with model: \(ollamaService.modelName)")
            } else {
                throw LLMServiceError.modelNotAvailable
            }
        } catch let error as LLMServiceError {
            isConnected = false
            currentService = mockService
            lastError = error
            print("⚠️ Ollama not available, using mock service: \(error.localizedDescription)")
        } catch {
            isConnected = false
            currentService = mockService
            lastError = LLMServiceError.networkError(error.localizedDescription)
            print("⚠️ Ollama connection failed, using mock service: \(error.localizedDescription)")
        }
    }
    
    func generateStory(request: StoryRequest) async throws -> String {
        return try await currentService.generateStory(request: request)
    }
    
    func translateStory(_ content: String, to language: TranslationLanguage) async throws -> String {
        return try await currentService.translateStory(content, to: language)
    }
    
    func switchToMockService() {
        currentService = mockService
        isConnected = false
        lastError = nil
    }
    
    func retryConnection() async {
        await testConnection()
    }
}