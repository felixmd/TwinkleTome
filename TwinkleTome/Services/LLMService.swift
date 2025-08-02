//
//  LLMService.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

// MARK: - Translation Language Enum
enum TranslationLanguage: String, CaseIterable {
    case spanish = "Spanish"
    case french = "French"
    case german = "German"
    case italian = "Italian"
    
    var displayName: String {
        return self.rawValue
    }
    
    var flag: String {
        switch self {
        case .spanish:
            return "🇪🇸"
        case .french:
            return "🇫🇷"
        case .german:
            return "🇩🇪"
        case .italian:
            return "🇮🇹"
        }
    }
}

// MARK: - LLM Service Protocol
protocol LLMService {
    /// Test if the LLM service is available and responding
    func heartbeat() async throws -> Bool
    
    /// Generate a story based on the provided request
    func generateStory(request: StoryRequest) async throws -> String
    
    /// Translate story content to the specified language
    func translateStory(_ content: String, to language: TranslationLanguage) async throws -> String
    
    /// Get the current model name being used
    var modelName: String { get }
    
    /// Check if the service is currently available
    var isAvailable: Bool { get async }
}

// MARK: - LLM Service Errors
enum LLMServiceError: LocalizedError {
    case modelNotAvailable
    case networkError(String)
    case invalidResponse
    case responseTimeout
    case modelLoadError
    case promptGenerationError
    
    var errorDescription: String? {
        switch self {
        case .modelNotAvailable:
            return "The story-telling model is not available. Please make sure Ollama is running with the Gemma3n model."
        case .networkError(let message):
            return "Network error: \(message)"
        case .invalidResponse:
            return "Received an invalid response from the story generator."
        case .responseTimeout:
            return "The story generator took too long to respond. Please try again."
        case .modelLoadError:
            return "Failed to load the story-telling model."
        case .promptGenerationError:
            return "Failed to create the story prompt."
        }
    }
}

// MARK: - Ollama Response Models
struct OllamaResponse: Codable {
    let model: String
    let createdAt: String
    let response: String?
    let done: Bool
    let context: [Int]?
    let totalDuration: Int?
    let loadDuration: Int?
    let promptEvalCount: Int?
    let promptEvalDuration: Int?
    let evalCount: Int?
    let evalDuration: Int?
    
    private enum CodingKeys: String, CodingKey {
        case model
        case createdAt = "created_at"
        case response
        case done
        case context
        case totalDuration = "total_duration"
        case loadDuration = "load_duration"
        case promptEvalCount = "prompt_eval_count"
        case promptEvalDuration = "prompt_eval_duration"
        case evalCount = "eval_count"
        case evalDuration = "eval_duration"
    }
}

struct OllamaRequest: Codable {
    let model: String
    let prompt: String
    let stream: Bool
    let options: OllamaOptions?
    
    struct OllamaOptions: Codable {
        let temperature: Double?
        let topP: Double?
        let maxTokens: Int?
        let stop: [String]?
        
        private enum CodingKeys: String, CodingKey {
            case temperature
            case topP = "top_p"
            case maxTokens = "num_predict"
            case stop
        }
    }
}

struct OllamaModelInfo: Codable {
    let name: String
    let modifiedAt: String
    let size: Int
    
    private enum CodingKeys: String, CodingKey {
        case name
        case modifiedAt = "modified_at"
        case size
    }
}

struct OllamaModelsResponse: Codable {
    let models: [OllamaModelInfo]
}