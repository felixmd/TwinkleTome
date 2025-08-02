//
//  StoryThemes.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

enum StoryTheme: String, CaseIterable, Codable {
    case mouse = "mouse"
    case hare = "hare"
    case dragon = "dragon"
    case unicorn = "unicorn"
    case robot = "robot"
    case bear = "bear"
    
    var displayName: String {
        switch self {
        case .mouse:
            return "Little Mouse, Big Dreams"
        case .hare:
            return "Speedy Hare Adventures"
        case .dragon:
            return "Friendly Dragon Tales"
        case .unicorn:
            return "Magical Unicorn Stories"
        case .robot:
            return "Helpful Robot Friends"
        case .bear:
            return "Gentle Bear Journeys"
        }
    }
    
    var imageName: String {
        return "theme_\(rawValue)"
    }
    
    var description: String {
        switch self {
        case .mouse:
            return "Tiny mice with enormous hearts and courage"
        case .hare:
            return "Quick hares racing through meadows with grace and wisdom"
        case .dragon:
            return "Gentle dragons who breathe kindness instead of fire"
        case .unicorn:
            return "Magical unicorns spreading rainbows and wonder"
        case .robot:
            return "Kind robots with caring circuits and helpful gears"
        case .bear:
            return "Cuddly bears exploring forests and making friends"
        }
    }
}