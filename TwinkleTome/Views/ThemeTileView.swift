//
//  ThemeTileView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct ThemeTileView: View {
    let theme: StoryTheme
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isPressed = false
                }
                action()
            }
        }) {
            VStack(spacing: 12) {
                // Theme Image
                Image(systemName: themeSystemImage)
                    .font(.system(size: 45, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(themeColor)
                            .shadow(color: themeColor.opacity(0.5), radius: 8, x: 0, y: 4)
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
                
                // Theme Title
                Text(theme.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // Theme Description
                Text(theme.description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .frame(width: 280, height: 250)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                themeColor.opacity(0.3),
                                themeColor.opacity(0.1)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? Color.yellow : Color.white.opacity(0.3),
                                lineWidth: isSelected ? 3 : 1
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.95 : (isSelected ? 1.05 : 1.0))
            .shadow(
                color: isSelected ? Color.yellow.opacity(0.5) : Color.black.opacity(0.3),
                radius: isSelected ? 12 : 6,
                x: 0,
                y: isSelected ? 6 : 3
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
    
    private var themeSystemImage: String {
        switch theme {
        case .mouse:
            return "pawprint.fill" // Tiny paws
        case .fox:
            return "leaf.arrow.triangle.circlepath" // Clever nature symbol
        case .dragon:
            return "flame.fill" // Fire breather
        case .unicorn:
            return "sparkles" // Rainbow magic
        case .robot:
            return "gearshape.2.fill" // Sparkle gears
        case .bear:
            return "drop.fill" // Honey drop
        }
    }
    
    private var themeColor: Color {
        switch theme {
        case .mouse:
            return .gray
        case .fox:
            return .orange
        case .dragon:
            return .red
        case .unicorn:
            return .pink
        case .robot:
            return .blue
        case .bear:
            return .mint
        }
    }
}

#Preview {
    VStack {
        HStack {
            ThemeTileView(theme: .fox, isSelected: false) { }
            ThemeTileView(theme: .unicorn, isSelected: true) { }
        }
        HStack {
            ThemeTileView(theme: .dragon, isSelected: false) { }
            ThemeTileView(theme: .robot, isSelected: false) { }
        }
    }
    .padding()
    .background(Color.black)
}