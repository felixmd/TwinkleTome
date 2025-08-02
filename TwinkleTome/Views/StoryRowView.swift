//
//  StoryRowView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import SwiftUI

struct StoryRowView: View {
    let story: Story
    let onTap: () -> Void
    let onDelete: (() -> Void)?
    
    @State private var isHovered: Bool = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Theme Icon
                themeIcon
                
                // Story Content
                VStack(alignment: .leading, spacing: 8) {
                    // Title and Star
                    HStack {
                        Text(story.displayTitle)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .lineLimit(2)
                        
                        Spacer()
                        
                        // Star icon for favorited stories (placeholder for future)
                        Image(systemName: "star.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.yellow.opacity(0.8))
                    }
                    
                    // Story Preview
                    Text(storyPreview)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    
                    // Metadata Row
                    HStack(spacing: 16) {
                        // Date
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text(story.formattedDate)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        // Moral
                        if story.moral != .none {
                            HStack(spacing: 4) {
                                Image(systemName: story.moral.iconName)
                                    .font(.system(size: 12))
                                    .foregroundColor(moralIconColor(for: story.moral))
                                
                                Text(story.moral.displayName)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        
                        Spacer()
                        
                        // Read indicator
                        HStack(spacing: 4) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text("Read")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                
                // Action Button (Delete or Chevron)
                if let onDelete = onDelete, isHovered {
                    Button(action: {
                        onDelete()
                    }) {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color.red.opacity(0.15))
                                    .overlay(
                                        Circle()
                                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .transition(.scale.combined(with: .opacity))
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(16)
            .background(rowBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1)
            )
            .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowOffsetY)
            .scaleEffect(isHovered ? 1.02 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isHovered)
    }
    
    // MARK: - View Components
    private var themeIcon: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: themeColors),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
            
            Image(systemName: story.theme.iconName)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.white)
        }
    }
    
    private var rowBackground: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(isHovered ? 0.15 : 0.1),
                Color.white.opacity(isHovered ? 0.08 : 0.05)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var borderColor: Color {
        isHovered ? Color.white.opacity(0.3) : Color.white.opacity(0.15)
    }
    
    private var shadowColor: Color {
        isHovered ? Color.black.opacity(0.3) : Color.black.opacity(0.15)
    }
    
    private var shadowRadius: CGFloat {
        isHovered ? 12 : 6
    }
    
    private var shadowOffsetY: CGFloat {
        isHovered ? 6 : 3
    }
    
    // MARK: - Computed Properties
    private var storyPreview: String {
        let cleanContent = story.content
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        if cleanContent.count > 120 {
            let endIndex = cleanContent.index(cleanContent.startIndex, offsetBy: 120)
            return String(cleanContent[..<endIndex]) + "..."
        }
        return cleanContent
    }
    
    private var themeColors: [Color] {
        switch story.theme {
        case .mouse:
            return [.purple, .indigo]  // Bright, magical colors for kids!
        case .hare:
            return [.orange, .red]     // Vibrant orange to red gradient for speedy hares!
        case .dragon:
            return [.green, .teal]     // Forest dragon with emerald colors!
        case .unicorn:
            return [.cyan, .blue]      // Magical cyan to blue gradient!
        case .robot:
            return [.blue, .cyan]
        case .bear:
            return [.brown, .orange]
        }
    }
    
    private func moralIconColor(for moral: Moral) -> Color {
        switch moral {
        case .kindness:
            return .red
        case .bravery:
            return .blue
        case .honesty:
            return .green
        case .friendship:
            return .purple
        case .sharing:
            return .orange
        case .none:
            return .gray
        }
    }
}

// MARK: - StoryTheme Extension
extension StoryTheme {
    var iconName: String {
        switch self {
        case .mouse:
            return "pawprint.fill"
        case .hare:
            return "hare.fill"
        case .dragon:
            return "wind"
        case .unicorn:
            return "sparkles"
        case .robot:
            return "gear.circle.fill"
        case .bear:
            return "leaf.fill"
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StoryRowView(story: Story.sampleStory, onTap: {
            print("Story tapped")
        }, onDelete: {
            print("Delete story tapped")
        })
        
        StoryRowView(story: Story(
            title: "The Brave Little Robot",
            content: "In a world full of circuits and sparks, there lived a little robot named Zippy who dreamed of helping others. One day, when the power went out in the whole city, Zippy had to be very brave to save the day...",
            theme: .robot,
            childName: "Alex",
            moral: .bravery
        ), onTap: {
            print("Robot story tapped")
        }, onDelete: {
            print("Delete robot story tapped")
        })
    }
    .padding()
    .background(Color.black)
}