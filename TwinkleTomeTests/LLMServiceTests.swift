//
//  LLMServiceTests.swift
//  TwinkleTomeTests
//
//  Created by Felix Devasia on 7/31/25.
//

import XCTest
@testable import TwinkleTome

final class LLMServiceTests: XCTestCase {
    
    var ollamaService: OllamaLLMService!
    
    override func setUpWithError() throws {
        super.setUp()
        ollamaService = OllamaLLMService()
    }
    
    override func tearDownWithError() throws {
        ollamaService = nil
        super.tearDown()
    }
    
    func testOllamaConnection() async throws {
        print("🔍 Testing Ollama connection...")
        
        do {
            let isAlive = try await ollamaService.heartbeat()
            print("✅ Ollama heartbeat successful: \(isAlive)")
            print("📱 Using model: \(ollamaService.modelName)")
            XCTAssertTrue(isAlive, "Ollama service should be alive")
        } catch {
            print("❌ Ollama connection failed: \(error)")
            print("💡 Make sure Ollama is running with: ollama serve")
            print("💡 And the gemma3n model is available: ollama pull gemma3n")
            XCTFail("Ollama connection failed: \(error)")
        }
    }
    
    func testStoryGeneration() async throws {
        print("📝 Testing story generation...")
        
        let testRequest = StoryRequest(
            theme: .fox,
            childName: "TestChild",
            moral: .kindness,
            wordCount: 100
        )
        
        do {
            let story = try await ollamaService.generateStory(request: testRequest)
            print("✅ Story generated successfully!")
            print("📖 Generated story:")
            print(story)
            print("📊 Story length: \(story.count) characters")
            
            XCTAssertFalse(story.isEmpty, "Generated story should not be empty")
            XCTAssertTrue(story.count > 50, "Story should be reasonable length")
            
        } catch {
            print("❌ Story generation failed: \(error)")
            XCTFail("Story generation failed: \(error)")
        }
    }
    
    func testPersonalizedStory() async throws {
        print("👤 Testing personalized story generation...")
        
        let testRequest = StoryRequest(
            theme: .unicorn,
            childName: "Emma",
            moral: .bravery,
            wordCount: 120
        )
        
        do {
            let story = try await ollamaService.generateStory(request: testRequest)
            print("✅ Personalized story generated!")
            print("📖 Generated story:")
            print(story)
            
            // Check if the story contains the child's name
            let containsName = story.contains("Emma")
            print("👶 Story contains child's name: \(containsName)")
            
            XCTAssertFalse(story.isEmpty, "Story should not be empty")
            // Note: We can't guarantee the LLM will use the name, so this is just informational
            
        } catch {
            print("❌ Personalized story generation failed: \(error)")
            XCTFail("Personalized story generation failed: \(error)")
        }
    }
    
    func testMockService() async throws {
        print("🧪 Testing Mock LLM Service...")
        
        let mockService = MockLLMService()
        
        // Test heartbeat
        let isAlive = try await mockService.heartbeat()
        print("✅ Mock service heartbeat: \(isAlive)")
        XCTAssertTrue(isAlive)
        
        // Test story generation
        let testRequest = StoryRequest(
            theme: .dragon,
            childName: "TestChild",
            moral: .friendship,
            wordCount: 100
        )
        
        let story = try await mockService.generateStory(request: testRequest)
        print("✅ Mock story generated:")
        print(story)
        
        XCTAssertFalse(story.isEmpty)
        XCTAssertTrue(story.contains("TestChild"))
    }
}