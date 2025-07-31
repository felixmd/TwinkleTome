//
//  Story.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

struct Story: Codable, Identifiable, Equatable {
    let id: UUID
    let title: String
    let content: String
    let theme: StoryTheme
    let childName: String?
    let moral: Moral
    let createdDate: Date
    
    init(title: String, content: String, theme: StoryTheme, childName: String?, moral: Moral) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.theme = theme
        self.childName = childName
        self.moral = moral
        self.createdDate = Date()
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdDate)
    }
    
    var displayTitle: String {
        if let childName = childName, !childName.isEmpty {
            return "\(title) - \(childName)'s Story"
        } else {
            return title
        }
    }
}

// MARK: - Sample Data for Development
extension Story {
    static let sampleStory = Story(
        title: "The Brave Little Mouse",
        content: "Once upon a time, in a cozy little house, there lived a brave little mouse named Squeaky. Despite being small, Squeaky had the biggest heart in the whole house. One day, when the family's cat got stuck in a tree, it was Squeaky who came up with the clever plan to help. Using teamwork and courage, Squeaky showed everyone that size doesn't matter when you have a brave heart. From that day on, all the animals in the house looked up to the little mouse who taught them that bravery comes in all sizes.",
        theme: .mouse,
        childName: "Sophie",
        moral: .bravery
    )
}