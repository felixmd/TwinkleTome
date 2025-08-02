//
//  GlowingBorder.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct GlowingBorder: ViewModifier {
    let color: Color
    let cornerRadius: CGFloat
    let intensity: GlowIntensity
    
    enum GlowIntensity {
        case subtle
        case medium
        case strong
        
        var properties: (lineWidth: CGFloat, blur1: CGFloat, blur2: CGFloat, blur3: CGFloat, opacity1: Double, opacity2: Double, opacity3: Double) {
            switch self {
            case .subtle:
                return (1, 0.5, 2, 4, 0.4, 0.2, 0.1)
            case .medium:
                return (2, 1, 4, 8, 0.6, 0.3, 0.2)
            case .strong:
                return (3, 2, 6, 12, 0.8, 0.4, 0.3)
            }
        }
    }
    
    func body(content: Content) -> some View {
        let props = intensity.properties
        
        content
            .overlay(
                // Primary border
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color.opacity(props.opacity1), lineWidth: props.lineWidth)
                    .blur(radius: props.blur1)
            )
            .overlay(
                // Secondary glow
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color.opacity(props.opacity2), lineWidth: props.lineWidth * 2)
                    .blur(radius: props.blur2)
            )
            .overlay(
                // Tertiary soft glow
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(color.opacity(props.opacity3), lineWidth: props.lineWidth * 4)
                    .blur(radius: props.blur3)
            )
    }
}

extension View {
    func glowingBorder(color: Color, cornerRadius: CGFloat = 12, intensity: GlowingBorder.GlowIntensity = .medium) -> some View {
        self.modifier(GlowingBorder(color: color, cornerRadius: cornerRadius, intensity: intensity))
    }
}

// MARK: - Animated Glowing Border
struct AnimatedGlowingBorder: ViewModifier {
    let colors: [Color]
    let cornerRadius: CGFloat
    let duration: Double
    
    @State private var animationOffset: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: colors),
                            startPoint: UnitPoint(x: animationOffset, y: 0),
                            endPoint: UnitPoint(x: animationOffset + 1, y: 1)
                        ),
                        lineWidth: 2
                    )
                    .blur(radius: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(colors.first?.opacity(0.3) ?? Color.clear, lineWidth: 4)
                    .blur(radius: 4)
            )
            .onAppear {
                withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                    animationOffset = 1
                }
            }
    }
}

extension View {
    func animatedGlowingBorder(colors: [Color], cornerRadius: CGFloat = 12, duration: Double = 3) -> some View {
        self.modifier(AnimatedGlowingBorder(colors: colors, cornerRadius: cornerRadius, duration: duration))
    }
}

// MARK: - Magical Sparkle Border
struct MagicalSparkleBorder: ViewModifier {
    let cornerRadius: CGFloat
    @State private var sparkleOpacity: Double = 0.3
    @State private var sparkleScale: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.yellow.opacity(sparkleOpacity),
                                Color.white.opacity(sparkleOpacity * 0.8),
                                Color.yellow.opacity(sparkleOpacity * 0.6)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .blur(radius: 1)
                    .scaleEffect(sparkleScale)
            )
            .overlay(
                // Sparkle dots around border
                SparkleDotsOverlay(cornerRadius: cornerRadius)
                    .opacity(sparkleOpacity)
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    sparkleOpacity = 0.8
                }
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    sparkleScale = 1.02
                }
            }
    }
}

struct SparkleDotsOverlay: View {
    let cornerRadius: CGFloat
    
    var body: some View {
        Canvas { context, size in
            let sparklePositions = [
                CGPoint(x: size.width * 0.1, y: size.height * 0.1),
                CGPoint(x: size.width * 0.9, y: size.height * 0.1),
                CGPoint(x: size.width * 0.1, y: size.height * 0.9),
                CGPoint(x: size.width * 0.9, y: size.height * 0.9),
                CGPoint(x: size.width * 0.5, y: size.height * 0.05),
                CGPoint(x: size.width * 0.05, y: size.height * 0.5),
                CGPoint(x: size.width * 0.95, y: size.height * 0.5),
                CGPoint(x: size.width * 0.5, y: size.height * 0.95)
            ]
            
            for position in sparklePositions {
                // Small sparkle star
                let starPath = Path { path in
                    let size: CGFloat = 3
                    path.move(to: CGPoint(x: position.x, y: position.y - size))
                    path.addLine(to: CGPoint(x: position.x + size * 0.3, y: position.y - size * 0.3))
                    path.addLine(to: CGPoint(x: position.x + size, y: position.y))
                    path.addLine(to: CGPoint(x: position.x + size * 0.3, y: position.y + size * 0.3))
                    path.addLine(to: CGPoint(x: position.x, y: position.y + size))
                    path.addLine(to: CGPoint(x: position.x - size * 0.3, y: position.y + size * 0.3))
                    path.addLine(to: CGPoint(x: position.x - size, y: position.y))
                    path.addLine(to: CGPoint(x: position.x - size * 0.3, y: position.y - size * 0.3))
                    path.closeSubpath()
                }
                
                context.fill(starPath, with: .color(Color.yellow.opacity(0.8)))
            }
        }
    }
}

extension View {
    func magicalSparkleBorder(cornerRadius: CGFloat = 12) -> some View {
        self.modifier(MagicalSparkleBorder(cornerRadius: cornerRadius))
    }
}

#Preview("Glowing Borders") {
    VStack(spacing: 30) {
        Text("Subtle Glow")
            .padding(20)
            .background(Color.blue.opacity(0.3))
            .glowingBorder(color: .blue, intensity: .subtle)
        
        Text("Medium Glow")
            .padding(20)
            .background(Color.green.opacity(0.3))
            .glowingBorder(color: .green, intensity: .medium)
        
        Text("Strong Glow")
            .padding(20)
            .background(Color.purple.opacity(0.3))
            .glowingBorder(color: .purple, intensity: .strong)
        
        Text("Animated Rainbow")
            .padding(20)
            .background(Color.black.opacity(0.5))
            .animatedGlowingBorder(colors: [.red, .orange, .yellow, .green, .blue, .purple])
        
        Text("Magical Sparkles")
            .padding(20)
            .background(Color.indigo.opacity(0.3))
            .magicalSparkleBorder()
    }
    .padding()
    .background(Color.black)
}