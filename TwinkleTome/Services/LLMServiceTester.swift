//
//  LLMServiceTester.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

/// Helper class for testing LLM services during development
class LLMServiceTester {
    
    /// Test the MockLLMService with various story requests
    static func testMockService() async {
        print("🧪 Testing MockLLMService...")
        
        let mockService = MockLLMService(shouldFail: false, responseDelay: 0.5)
        
        // Test 1: Heartbeat
        print("\n1. Testing heartbeat...")
        do {
            let isAlive = try await mockService.heartbeat()
            print("✅ Heartbeat successful: \(isAlive)")
            print("📱 Model name: \(mockService.modelName)")
        } catch {
            print("❌ Heartbeat failed: \(error)")
        }
        
        // Test 2: Basic story generation
        print("\n2. Testing basic story generation...")
        let basicRequest = StoryRequest(
            theme: .hare,
            childName: nil,
            moral: .none,
            wordCount: 150
        )
        
        do {
            let story = try await mockService.generateStory(request: basicRequest)
            print("✅ Basic story generated:")
            print("📖 \(story)")
        } catch {
            print("❌ Story generation failed: \(error)")
        }
        
        // Test 3: Personalized story with name and moral
        print("\n3. Testing personalized story...")
        let personalizedRequest = StoryRequest(
            theme: .unicorn,
            childName: "Emma",
            moral: .kindness,
            wordCount: 150
        )
        
        do {
            let story = try await mockService.generateStory(request: personalizedRequest)
            print("✅ Personalized story generated:")
            print("📖 \(story)")
        } catch {
            print("❌ Personalized story generation failed: \(error)")
        }
        
        // Test 4: Test all themes
        print("\n4. Testing all story themes...")
        for theme in StoryTheme.allCases {
            let request = StoryRequest(
                theme: theme,
                childName: "TestChild",
                moral: .friendship,
                wordCount: 100
            )
            
            do {
                let story = try await mockService.generateStory(request: request)
                print("✅ \(theme.displayName): \(story.prefix(50))...")
            } catch {
                print("❌ \(theme.displayName) failed: \(error)")
            }
        }
        
        print("\n🎉 MockLLMService testing completed!")
    }
    
    /// Test the LLMServiceManager with automatic fallback
    @MainActor
    static func testServiceManager() async {
        print("🧪 Testing LLMServiceManager...")
        
        let serviceManager = LLMServiceManager()
        
        // Wait a moment for initial connection test
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        print("📊 Service Manager Status:")
        print("   - Is Connected: \(serviceManager.isConnected)")
        print("   - Current Service: \(serviceManager.currentService.modelName)")
        if let error = serviceManager.lastError {
            print("   - Last Error: \(error.localizedDescription)")
        }
        
        // Test story generation through manager
        let testRequest = StoryRequest(
            theme: .dragon,
            childName: "Alex",
            moral: .bravery,
            wordCount: 150
        )
        
        do {
            let story = try await serviceManager.generateStory(request: testRequest)
            print("✅ Story generated through manager:")
            print("📖 \(story)")
        } catch {
            print("❌ Story generation through manager failed: \(error)")
        }
        
        print("\n🎉 LLMServiceManager testing completed!")
    }
    
    /// Test failure scenarios
    static func testFailureScenarios() async {
        print("🧪 Testing failure scenarios...")
        
        // Test mock service configured to fail
        let failingService = MockLLMService(shouldFail: true)
        
        print("\n1. Testing failing heartbeat...")
        do {
            _ = try await failingService.heartbeat()
            print("❌ Expected failure but got success")
        } catch {
            print("✅ Heartbeat correctly failed: \(error)")
        }
        
        print("\n2. Testing failing story generation...")
        let request = StoryRequest(theme: .mouse, childName: nil, moral: .none)
        do {
            _ = try await failingService.generateStory(request: request)
            print("❌ Expected failure but got success")
        } catch {
            print("✅ Story generation correctly failed: \(error)")
        }
        
        print("\n🎉 Failure scenario testing completed!")
    }
}