//
//  ParchmentBackground.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct ParchmentBackground: View {
    let cornerRadius: CGFloat = 12
    
    var body: some View {
        ZStack {
            // Base parchment shape with gradient
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.96, green: 0.93, blue: 0.86), // Light cream
                            Color(red: 0.94, green: 0.90, blue: 0.82), // Slightly darker cream
                            Color(red: 0.92, green: 0.88, blue: 0.80)  // Aged cream
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    // Subtle paper texture using small dots
                    PaperTexture()
                        .opacity(0.3)
                )
                .overlay(
                    // Age spots and coffee stains
                    AgeSpots()
                        .opacity(0.4)
                )
                .overlay(
                    // Worn edges effect
                    WornEdges(cornerRadius: cornerRadius)
                        .opacity(0.6)
                )
                .shadow(
                    color: Color.black.opacity(0.15),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        }
    }
}

// MARK: - Paper Texture Component
struct PaperTexture: View {
    var body: some View {
        Canvas { context, size in
            // Create subtle paper grain texture
            for _ in 0..<200 {
                let x = Double.random(in: 0...size.width)
                let y = Double.random(in: 0...size.height)
                let dotSize = Double.random(in: 0.5...1.5)
                
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: dotSize, height: dotSize)),
                    with: .color(Color.brown.opacity(0.1))
                )
            }
        }
    }
}

// MARK: - Age Spots Component
struct AgeSpots: View {
    var body: some View {
        Canvas { context, size in
            let spots = [
                (x: size.width * 0.15, y: size.height * 0.2, radius: 8.0),
                (x: size.width * 0.8, y: size.height * 0.15, radius: 6.0),
                (x: size.width * 0.25, y: size.height * 0.85, radius: 10.0),
                (x: size.width * 0.9, y: size.height * 0.75, radius: 5.0),
                (x: size.width * 0.1, y: size.height * 0.6, radius: 7.0),
                (x: size.width * 0.7, y: size.height * 0.9, radius: 4.0)
            ]
            
            for spot in spots {
                // Create gradient for coffee stain effect
                let gradient = Gradient(colors: [
                    Color.brown.opacity(0.2),
                    Color.brown.opacity(0.1),
                    Color.brown.opacity(0.05)
                ])
                
                // Create ellipse path for the spot
                let spotPath = Path(ellipseIn: CGRect(
                    x: spot.x - spot.radius,
                    y: spot.y - spot.radius,
                    width: spot.radius * 2,
                    height: spot.radius * 2
                ))
                
                // Fill with solid color (simplified approach for Canvas)
                context.fill(spotPath, with: .color(Color.brown.opacity(0.15)))
                
                // Add inner darker spot
                let innerSpotPath = Path(ellipseIn: CGRect(
                    x: spot.x - spot.radius * 0.3,
                    y: spot.y - spot.radius * 0.3,
                    width: spot.radius * 0.6,
                    height: spot.radius * 0.6
                ))
                context.fill(innerSpotPath, with: .color(Color.brown.opacity(0.25)))
            }
        }
    }
}

// MARK: - Worn Edges Component
struct WornEdges: View {
    let cornerRadius: CGFloat
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.brown.opacity(0.3),
                        Color.brown.opacity(0.1),
                        Color.brown.opacity(0.2)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
            .overlay(
                // Corner wear effects
                CornerWear(cornerRadius: cornerRadius)
            )
    }
}

// MARK: - Corner Wear Component
struct CornerWear: View {
    let cornerRadius: CGFloat
    
    var body: some View {
        Canvas { context, size in
            // Add small worn spots near corners
            let wornSpots = [
                (x: cornerRadius, y: cornerRadius, size: 3.0),
                (x: size.width - cornerRadius, y: cornerRadius, size: 2.5),
                (x: cornerRadius, y: size.height - cornerRadius, size: 4.0),
                (x: size.width - cornerRadius, y: size.height - cornerRadius, size: 2.0)
            ]
            
            for spot in wornSpots {
                context.fill(
                    Path(ellipseIn: CGRect(
                        x: spot.x - spot.size/2,
                        y: spot.y - spot.size/2,
                        width: spot.size,
                        height: spot.size
                    )),
                    with: .color(Color.brown.opacity(0.3))
                )
            }
        }
    }
}

// MARK: - Magical Parchment (Enhanced Version)
struct MagicalParchment: View {
    @State private var glowIntensity: Double = 0.5
    
    var body: some View {
        ParchmentBackground()
            .overlay(
                // Subtle magical glow around edges
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        Color.yellow.opacity(0.3),
                        lineWidth: 1
                    )
                    .blur(radius: 2)
                    .opacity(glowIntensity)
            )
            .onAppear {
                // Subtle glow animation
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                    glowIntensity = 0.8
                }
            }
    }
}

#Preview("Basic Parchment") {
    VStack {
        Text("Once upon a time, in a magical forest...")
            .font(.title2)
            .padding(30)
            .background(ParchmentBackground())
            .padding(20)
    }
    .frame(width: 400, height: 300)
    .background(Color.black)
}

#Preview("Magical Parchment") {
    VStack {
        Text("Once upon a time, in a magical forest far, far away, there lived a little fox who had the most wonderful adventures...")
            .font(.title2)
            .padding(30)
            .background(MagicalParchment())
            .padding(20)
    }
    .frame(width: 400, height: 300)
    .background(Color.black)
}