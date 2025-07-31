//
//  StoryThemes.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

enum StoryTheme: String, CaseIterable, Codable {
    case mouse = "mouse"
    case fox = "fox"
    case dragon = "dragon"
    case unicorn = "unicorn"
    case robot = "robot"
    case bear = "bear"
    
    var displayName: String {
        switch self {
        case .mouse:
            return "Story of a Mouse"
        case .fox:
            return "Story of a Fox"
        case .dragon:
            return "Dragon Adventure"
        case .unicorn:
            return "Unicorn Magic"
        case .robot:
            return "Robot Friend"
        case .bear:
            return "Bear's Journey"
        }
    }
    
    var imageName: String {
        return "theme_\(rawValue)"
    }
    
    var description: String {
        switch self {
        case .mouse:
            return "A tiny mouse with big dreams"
        case .fox:
            return "A clever fox on an adventure"
        case .dragon:
            return "A friendly dragon's tale"
        case .unicorn:
            return "Magical unicorn stories"
        case .robot:
            return "A helpful robot companion"
        case .bear:
            return "A gentle bear's adventure"
        }
    }
}