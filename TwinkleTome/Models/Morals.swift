//
//  Morals.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

enum Moral: String, CaseIterable, Codable {
    case kindness = "kindness"
    case bravery = "bravery"
    case honesty = "honesty"
    case friendship = "friendship"
    case sharing = "sharing"
    case none = "none"
    
    var displayName: String {
        switch self {
        case .kindness:
            return "Kindness"
        case .bravery:
            return "Bravery"
        case .honesty:
            return "Honesty"
        case .friendship:
            return "Friendship"
        case .sharing:
            return "Sharing"
        case .none:
            return "No Moral"
        }
    }
    
    var iconName: String {
        switch self {
        case .kindness:
            return "heart.fill"
        case .bravery:
            return "shield.fill"
        case .honesty:
            return "checkmark.seal.fill"
        case .friendship:
            return "person.2.fill"
        case .sharing:
            return "gift.fill"
        case .none:
            return "minus.circle"
        }
    }
    
    var description: String {
        switch self {
        case .kindness:
            return "Being caring and helpful to others"
        case .bravery:
            return "Having courage in difficult situations"
        case .honesty:
            return "Always telling the truth"
        case .friendship:
            return "The importance of good friends"
        case .sharing:
            return "Sharing with others brings joy"
        case .none:
            return "Just a fun story"
        }
    }
}