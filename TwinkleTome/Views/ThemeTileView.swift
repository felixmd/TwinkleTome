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
            )
            .overlay(
                // Primary glowing border
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                glowColor.opacity(0.8),
                                glowColor.opacity(0.6),
                                glowColor.opacity(0.4)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected ? 3 : 2
                    )
                    .blur(radius: 1)
            )
            .overlay(
                // Secondary outer glow
                RoundedRectangle(cornerRadius: 16)
                    .stroke(glowColor.opacity(isSelected ? 0.4 : 0.2), lineWidth: 4)
                    .blur(radius: 4)
            )
            .overlay(
                // Tertiary soft glow
                RoundedRectangle(cornerRadius: 16)
                    .stroke(glowColor.opacity(isSelected ? 0.3 : 0.1), lineWidth: 8)
                    .blur(radius: 8)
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
        case .hare:
            return "hare.fill" // Perfect hare SF Symbol!
        case .dragon:
            return "flame.fill" // Classic fire-breathing dragon!
        case .unicorn:
            return "moon.stars.fill" // Celestial magic with stars!
        case .robot:
            return "gearshape.2.fill" // Sparkle gears
        case .bear:
            return "drop.fill" // Honey drop
        }
    }
    
    private var themeColor: Color {
        switch theme {
        case .mouse:
            return .purple  // Much more vibrant and kid-friendly!
        case .hare:
            return .brown   // Natural earthy brown for hares
        case .dragon:
            return .green   // Changed to green for fierce forest dragon!
        case .unicorn:
            return .cyan    // Changed to magical cyan/turquoise!
        case .robot:
            return .blue
        case .bear:
            return .mint
        }
    }
    
    private var glowColor: Color {
        // Use theme color for glow, but yellow when selected for special effect
        return isSelected ? .yellow : themeColor
    }
}

#Preview {
    VStack {
        HStack {
            ThemeTileView(theme: .hare, isSelected: false) { }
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