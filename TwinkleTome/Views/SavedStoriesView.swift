//
//  SavedStoriesView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import SwiftUI

struct SavedStoriesView: View {
    @Binding var navigationPath: NavigationPath
    @State private var storyToDelete: Story? = nil
    @State private var showingDeleteAlert: Bool = false
    
    private let storyStorage = StoryStorageService.shared
    
    var body: some View {
        ZStack {
            // Ensure background fills entire space
            backgroundGradient
            
            VStack(spacing: 0) {
                headerSection
                
                if storyStorage.isLoading {
                    loadingSection
                } else if storyStorage.savedStories.isEmpty {
                    emptyStateSection
                } else {
                    storiesListSection
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("My Stories")
        .onAppear {
            Task {
                await storyStorage.loadAllStories()
            }
        }
        .alert("Error", isPresented: .constant(storyStorage.errorMessage != nil)) {
            Button("OK") { 
                storyStorage.clearError()
            }
            Button("Retry") {
                storyStorage.clearError()
                Task {
                    await storyStorage.loadAllStories()
                }
            }
        } message: {
            Text(storyStorage.errorMessage ?? "Unknown error occurred")
        }
        .alert("Delete Story", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {
                storyToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let story = storyToDelete {
                    Task {
                        await storyStorage.deleteStory(withId: story.id)
                    }
                }
                storyToDelete = nil
            }
        } message: {
            if let story = storyToDelete {
                Text("Are you sure you want to delete \"\(story.displayTitle)\"? This action cannot be undone.")
            }
        }
    }
    
    // MARK: - View Components
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "book.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.yellow)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("My Story Collection")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("\(storyStorage.savedStories.count) magical \(storyStorage.savedStories.count == 1 ? "story" : "stories")")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await storyStorage.refreshStories()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .opacity(storyStorage.isLoading ? 0.5 : 1.0)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(storyStorage.isLoading)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            Divider()
                .background(Color.white.opacity(0.3))
                .padding(.horizontal, 20)
        }
    }
    
    private var loadingSection: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
            
            Text("Loading your stories...")
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 24) {
            Image(systemName: "book.closed")
                .font(.system(size: 80))
                .foregroundColor(.white.opacity(0.3))
            
            VStack(spacing: 12) {
                Text("No Stories Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Create your first magical story to see it here!")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                // Navigate back to theme selection
                navigationPath.removeLast(navigationPath.count)
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                    Text("Create First Story")
                        .fontWeight(.semibold)
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.vertical, 14)
                .padding(.horizontal, 24)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
                .shadow(color: .blue.opacity(0.4), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var storiesListSection: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(storyStorage.savedStories) { story in
                    StoryRowView(story: story, onTap: {
                        // Navigate to story display with page turn animation
                        withAnimation(.easeInOut(duration: 0.8)) {
                            navigationPath.append("savedStory:\(story.id.uuidString)")
                        }
                    }, onDelete: {
                        storyToDelete = story
                        showingDeleteAlert = true
                    })
                    .contextMenu {
                        Button(action: {
                            storyToDelete = story
                            showingDeleteAlert = true
                        }) {
                            Label("Delete Story", systemImage: "trash")
                        }
                        .foregroundColor(.red)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .refreshable {
            await storyStorage.refreshStories()
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [.black.opacity(0.8), .indigo.opacity(0.6)]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea(.all)
    }
    
    // MARK: - Helper Functions
}

#Preview {
    NavigationStack {
        SavedStoriesView(navigationPath: .constant(NavigationPath()))
    }
}