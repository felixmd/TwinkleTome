//
//  StoryRequest.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

struct StoryRequest: Codable {
    let theme: StoryTheme
    let childName: String?
    let moral: Moral
    let wordCount: Int
    
    init(theme: StoryTheme, childName: String?, moral: Moral, wordCount: Int = 150) {
        self.theme = theme
        self.childName = childName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? nil : childName?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.moral = moral
        self.wordCount = wordCount
    }
    
    var promptText: String {
        var prompt = "Write a short, kid-friendly bedtime story about \(theme.description.lowercased())"
        
        if let childName = childName {
            prompt += " featuring a child named \(childName)"
        }
        
        if moral != .none {
            prompt += " that teaches about \(moral.description.lowercased())"
        }
        
        prompt += ". The story should be approximately \(wordCount) words, suitable for children aged 3-8, with simple language, positive themes, and a happy ending. Ensure the content is completely safe and appropriate for young children. Make it magical and engaging."
        
        return prompt
    }
    
    var storyTitle: String {
        if let childName = childName {
            return "\(childName) and the \(theme.displayName.replacingOccurrences(of: "Story of a ", with: ""))"
        } else {
            return theme.displayName
        }
    }
}

// MARK: - Sample Data for Development
extension StoryRequest {
    static let sampleRequest = StoryRequest(
        theme: .hare,
        childName: "Emma",
        moral: .kindness,
        wordCount: 150
    )
    
    static let sampleRequestNoName = StoryRequest(
        theme: .dragon,
        childName: nil,
        moral: .none,
        wordCount: 150
    )
}