//
//  Font+Custom.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI
import AppKit

extension Font {
    /// Custom fonts for TwinkleTome with fallbacks
    static func storyTitle(size: CGFloat = 28) -> Font {
        // Try Noteworthy first, fallback to system fonts
        if NSFont(name: "Noteworthy-Bold", size: size) != nil {
            return .custom("Noteworthy-Bold", size: size)
        } else if NSFont(name: "Chalkduster", size: size) != nil {
            return .custom("Chalkduster", size: size)
        } else {
            // Fallback to system font with playful weight
            return .system(size: size, weight: .bold, design: .rounded)
        }
    }
    
    static func storyBody(size: CGFloat = 18) -> Font {
        // Try Noteworthy first, fallback to readable system fonts
        if NSFont(name: "Noteworthy-Bold", size: size) != nil {
            return .custom("Noteworthy-Bold", size: size)
        } else if NSFont(name: "Bradley Hand", size: size) != nil {
            return .custom("Bradley Hand", size: size)
        } else {
            // Fallback to system font with rounded design for friendliness
            return .system(size: size, weight: .medium, design: .rounded)
        }
    }
    
    static func magicalText(size: CGFloat = 16) -> Font {
        // For smaller magical elements
        if NSFont(name: "Zapfino", size: size) != nil {
            return .custom("Zapfino", size: size)
        } else if NSFont(name: "Snell Roundhand", size: size) != nil {
            return .custom("Snell Roundhand", size: size)
        } else {
            return .system(size: size, weight: .medium, design: .serif)
        }
    }
    
    /// Check available fonts (useful for debugging)
    static func printAvailableFonts() {
        let fontFamilies = NSFontManager.shared.availableFontFamilies.sorted()
        for family in fontFamilies {
            print("Font Family: \(family)")
            if let fontNames = NSFontManager.shared.availableMembers(ofFontFamily: family) {
                for fontInfo in fontNames {
                    if let fontName = fontInfo[0] as? String {
                        print("  - \(fontName)")
                    }
                }
            }
        }
    }
}

// MARK: - Font Preview Helper
struct FontPreviewView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Once Upon a Time...")
                .font(.storyTitle())
                .foregroundColor(.white)
            
            Text("There was a magical kingdom where all the children lived happily ever after. The end.")
                .font(.storyBody())
                .foregroundColor(.black)
                .padding()
                .background(Color.white.opacity(0.9))
                .cornerRadius(12)
            
            Text("✨ Magical ✨")
                .font(.magicalText())
                .foregroundColor(.yellow)
        }
        .padding()
        .background(Color.blue.opacity(0.3))
    }
}

#Preview {
    FontPreviewView()
}