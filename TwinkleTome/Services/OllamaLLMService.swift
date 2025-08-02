//
//  OllamaLLMService.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

class OllamaLLMService: LLMService {
    // MARK: - Configuration
    private let baseURL: String
    private let session: URLSession
    private(set) var modelName: String
    
    // MARK: - Initialization
    init(baseURL: String = "http://localhost:11434", modelName: String = "gemma3n") {
        self.baseURL = baseURL
        self.modelName = modelName
        self.session = URLSession.shared
    }
    
    // MARK: - LLMService Protocol Implementation
    var isAvailable: Bool {
        get async {
            do {
                return try await heartbeat()
            } catch {
                return false
            }
        }
    }
    
    func heartbeat() async throws -> Bool {
        // First check if Ollama is running
        guard await isOllamaRunning() else {
            throw LLMServiceError.networkError("Ollama service is not running")
        }
        
        // Check if our model is available
        guard await isModelAvailable() else {
            throw LLMServiceError.modelNotAvailable
        }
        
        // Test with a simple prompt
        let testRequest = StoryRequest(
            theme: .mouse,
            childName: nil,
            moral: .none,
            wordCount: 10
        )
        
        do {
            let response = try await generateStory(request: testRequest)
            return !response.isEmpty
        } catch {
            throw LLMServiceError.modelLoadError
        }
    }
    
    func generateStory(request: StoryRequest) async throws -> String {
        let prompt = buildStoryPrompt(from: request)
        
        let ollamaRequest = OllamaRequest(
            model: modelName,
            prompt: prompt,
            stream: false,
            options: OllamaRequest.OllamaOptions(
                temperature: 0.8,
                topP: 0.9,
                maxTokens: 300,
                stop: ["Human:", "Assistant:", "\n\nHuman:", "\n\nAssistant:"]
            )
        )
        
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            throw LLMServiceError.networkError("Invalid URL")
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = 60.0
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(ollamaRequest)
        } catch {
            throw LLMServiceError.promptGenerationError
        }
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw LLMServiceError.invalidResponse
            }
            
            let ollamaResponse = try JSONDecoder().decode(OllamaResponse.self, from: data)
            
            guard let storyText = ollamaResponse.response, !storyText.isEmpty else {
                throw LLMServiceError.invalidResponse
            }
            
            return cleanStoryResponse(storyText)
            
        } catch is DecodingError {
            throw LLMServiceError.invalidResponse
        } catch {
            throw LLMServiceError.networkError(error.localizedDescription)
        }
    }
    
    func translateStory(_ content: String, to language: TranslationLanguage) async throws -> String {
        let prompt = buildTranslationPrompt(content: content, targetLanguage: language)
        
        let ollamaRequest = OllamaRequest(
            model: modelName,
            prompt: prompt,
            stream: false,
            options: OllamaRequest.OllamaOptions(
                temperature: 0.3, // Lower temperature for more consistent translations
                topP: 0.9,
                maxTokens: 500,
                stop: ["Human:", "Assistant:", "\n\nHuman:", "\n\nAssistant:"]
            )
        )
        
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            throw LLMServiceError.networkError("Invalid URL")
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = 60.0
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(ollamaRequest)
        } catch {
            throw LLMServiceError.promptGenerationError
        }
        
        do {
            let (data, response) = try await session.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw LLMServiceError.invalidResponse
            }
            
            let ollamaResponse = try JSONDecoder().decode(OllamaResponse.self, from: data)
            
            guard let translatedText = ollamaResponse.response, !translatedText.isEmpty else {
                throw LLMServiceError.invalidResponse
            }
            
            return cleanTranslationResponse(translatedText)
            
        } catch is DecodingError {
            throw LLMServiceError.invalidResponse
        } catch {
            throw LLMServiceError.networkError(error.localizedDescription)
        }
    }
    
    // MARK: - Private Helper Methods
    private func isOllamaRunning() async -> Bool {
        guard let url = URL(string: "\(baseURL)/api/tags") else { return false }
        
        do {
            let (_, response) = try await session.data(from: url)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
    
    private func isModelAvailable() async -> Bool {
        guard let url = URL(string: "\(baseURL)/api/tags") else { return false }
        
        do {
            let (data, _) = try await session.data(from: url)
            let modelsResponse = try JSONDecoder().decode(OllamaModelsResponse.self, from: data)
            return modelsResponse.models.contains { $0.name.contains(modelName) }
        } catch {
            return false
        }
    }
    
    private func buildStoryPrompt(from request: StoryRequest) -> String {
        let characterName = getDefaultCharacterName(for: request.theme)
        
        var prompt = """
        You are a master storyteller creating magical bedtime stories for young children aged 3-8. 
        Create an engaging, memorable story that is:
        - Safe and appropriate for young children
        - Exciting with adventure and wonder
        - Easy to understand with simple, vivid language
        - Approximately \(request.wordCount) words
        - Has a clear beginning, middle, and satisfying end
        
        STORY REQUIREMENTS:
        - Theme: \(request.theme.description)
        - Main character: \(characterName)
        """
        
        if let childName = request.childName, !childName.isEmpty {
            prompt += """
            - Story listener: \(childName) (address the child directly at the beginning and end)
            """
        }
        
        if request.moral != .none {
            prompt += """
            
            IMPORTANT - MORAL LESSON INTEGRATION:
            The story MUST demonstrate "\(request.moral.description)" in a natural, engaging way:
            \(getMoralGuidance(for: request.moral))
            
            Make the moral lesson the HEART of the story - not just mentioned, but experienced through the character's journey, choices, and growth.
            """
        }
        
        prompt += """
        
        STORYTELLING GUIDELINES:
        - Start with "Once upon a time" or similar magical opening
        """
        
        if let childName = request.childName, !childName.isEmpty {
            prompt += """
        - Begin by addressing \(childName) personally: "Hello \(childName), let me tell you about..."
        - End by speaking directly to \(childName): "And that's the story of [character]. Good night, \(childName)!"
        """
        }
        
        prompt += """
        - Include vivid descriptions that spark imagination
        - Create a challenge or problem the character must face
        - Show character growth and learning
        - End with a warm, satisfying conclusion
        - Use dialogue to bring characters to life
        - Include sensory details (what they see, hear, feel)
        - Keep the main character's name as \(getDefaultCharacterName(for: request.theme)) throughout
        
        Write a complete, enchanting bedtime story now:
        """
        
        return prompt
    }
    
    private func getDefaultCharacterName(for theme: StoryTheme) -> String {
        switch theme {
        case .mouse: return "Squeaky the mouse"
        case .hare: return "Swift the hare"
        case .dragon: return "Ember the dragon"
        case .unicorn: return "Starlight the unicorn"
        case .robot: return "Zippy the robot"
        case .bear: return "Honey the bear"
        }
    }
    
    private func getMoralGuidance(for moral: Moral) -> String {
        switch moral {
        case .kindness:
            return """
            - Show the character being kind to someone who needs help
            - Demonstrate how kindness creates friendship and joy
            - Include a moment where kindness solves a problem or makes someone feel better
            - Show how being kind makes the character feel good too
            """
        case .bravery:
            return """
            - Present a scary or challenging situation the character must face
            - Show the character feeling afraid but choosing to be brave anyway
            - Demonstrate that being brave doesn't mean not being scared
            - Include how bravery helps protect or save someone/something important
            """
        case .honesty:
            return """
            - Create a situation where the character is tempted to lie or hide the truth
            - Show the consequences of dishonesty and the relief of telling the truth
            - Demonstrate how honesty builds trust with friends and family
            - Include a moment where telling the truth, though difficult, leads to a better outcome
            """
        case .friendship:
            return """
            - Show characters working together to solve a problem
            - Demonstrate how friends support each other through difficult times
            - Include scenes of sharing, caring, and understanding between friends
            - Show how friendship makes adventures more fun and challenges easier
            """
        case .sharing:
            return """
            - Present a situation where the character has something others want or need
            - Show the joy that comes from sharing with others
            - Demonstrate how sharing creates stronger bonds and friendships
            - Include how sharing often leads to receiving unexpected kindness in return
            """
        case .none:
            return ""
        }
    }
    
    private func cleanStoryResponse(_ response: String) -> String {
        let cleaned = response
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "  ", with: " ")
        
        // Remove any potential prompt injection leftovers
        let lines = cleaned.components(separatedBy: .newlines)
        let storyLines = lines.filter { line in
            let lowercased = line.lowercased()
            return !lowercased.contains("human:") &&
                   !lowercased.contains("assistant:") &&
                   !lowercased.contains("system:") &&
                   !line.trimmingCharacters(in: .whitespaces).isEmpty
        }
        
        return storyLines.joined(separator: "\n")
    }
    
    private func buildTranslationPrompt(content: String, targetLanguage: TranslationLanguage) -> String {
        let languageSpecificGuidance = getLanguageSpecificGuidance(for: targetLanguage)
        
        return """
        You are an expert translator specializing in children's literature. Your task is to translate this bedtime story into \(targetLanguage.displayName) while maintaining its magical, child-friendly tone.
        
        TRANSLATION REQUIREMENTS:
        - Preserve the story's emotional impact and magical feel
        - Use age-appropriate vocabulary for children aged 3-8
        - Maintain the narrative structure and flow
        - Keep character names unchanged unless they have natural equivalents
        - Preserve any direct addresses to children (keep names like "Hello [Child's name]")
        - Ensure cultural appropriateness for \(targetLanguage.displayName)-speaking families
        
        \(languageSpecificGuidance)
        
        ORIGINAL STORY TO TRANSLATE:
        \(content)
        
        Please provide only the translated story in \(targetLanguage.displayName), maintaining the exact same structure and paragraphing:
        """
    }
    
    private func getLanguageSpecificGuidance(for language: TranslationLanguage) -> String {
        switch language {
        case .spanish:
            return """
            SPANISH TRANSLATION NOTES:
            - Use formal "usted" or informal "tú" appropriately for children
            - Include diminutives (-ito, -ita) where they enhance the story's warmth
            - Use Latin American Spanish that's widely understood
            """
        case .french:
            return """
            FRENCH TRANSLATION NOTES:
            - Use "tu" form for addressing children
            - Include appropriate French expressions for storytelling
            - Ensure proper gender agreement for all nouns and adjectives
            """
        case .german:
            return """
            GERMAN TRANSLATION NOTES:
            - Use "du" form for addressing children
            - Apply proper German sentence structure and word order
            - Include appropriate diminutives where they add warmth
            """
        case .italian:
            return """
            ITALIAN TRANSLATION NOTES:
            - Use "tu" form for addressing children
            - Include Italian storytelling expressions and warmth
            - Ensure proper gender agreement and melodic flow
            """
        }
    }
    
    private func cleanTranslationResponse(_ response: String) -> String {
        let cleaned = response
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "  ", with: " ")
        
        // Remove any meta-commentary or translation notes
        let lines = cleaned.components(separatedBy: .newlines)
        let storyLines = lines.filter { line in
            let lowercased = line.lowercased()
            return !lowercased.contains("translation:") &&
                   !lowercased.contains("note:") &&
                   !lowercased.contains("guidance:") &&
                   !lowercased.contains("here is") &&
                   !lowercased.contains("here's") &&
                   !line.trimmingCharacters(in: .whitespaces).isEmpty
        }
        
        return storyLines.joined(separator: "\n")
    }
    
    // MARK: - Public Configuration Methods
    func updateModel(_ newModelName: String) {
        self.modelName = newModelName
    }
}