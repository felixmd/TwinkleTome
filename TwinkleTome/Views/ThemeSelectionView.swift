//
//  ThemeSelectionView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct ThemeSelectionView: View {
    @State private var selectedTheme: StoryTheme?
    
    let columns = [
        GridItem(.fixed(280), spacing: 40),
        GridItem(.fixed(280))
    ]
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow)
                        
                        Text("Choose Your Story Theme")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Pick a magical adventure to begin")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Theme Grid
                    LazyVGrid(columns: columns, spacing: 32) {
                        ForEach(StoryTheme.allCases, id: \.self) { theme in
                            ThemeTileView(
                                theme: theme,
                                isSelected: selectedTheme == theme
                            ) {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    selectedTheme = theme
                                }
                                
                                // Scroll to continue button after a brief delay
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation(.easeInOut(duration: 0.8)) {
                                        proxy.scrollTo("continueButton", anchor: .center)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Continue Button
                    if selectedTheme != nil {
                        Button(action: {
                            // Navigate to personalization view
                        }) {
                            HStack {
                                Image(systemName: "arrow.right.circle.fill")
                                Text("Continue")
                                    .fontWeight(.semibold)
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 32)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                        .transition(.scale.combined(with: .opacity))
                        .id("continueButton")
                    }
                }
                .padding(.bottom, 20)
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.black.opacity(0.8), .blue.opacity(0.3)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
            )
            .animation(.easeInOut(duration: 0.3), value: selectedTheme)
        }
    }
}

#Preview {
    ThemeSelectionView()
}