//
//  TwinkleTomeApp.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/30/25.
//

import SwiftUI

@main
struct TwinkleTomeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 700, minHeight: 800)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 700, height: 800)
        .commands {
            TwinkleTomeCommands()
        }
    }
}

struct TwinkleTomeCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Story...") {
                // This will be handled by the ContentView's notification system
                NotificationCenter.default.post(name: .newStory, object: nil)
            }
            .keyboardShortcut("n", modifiers: .command)
        }
        
        CommandGroup(after: .newItem) {
            Button("My Stories...") {
                // Navigate to saved stories
                NotificationCenter.default.post(name: .showSavedStories, object: nil)
            }
            .keyboardShortcut("m", modifiers: [.command, .shift])
            
            Divider()
        }
        
        CommandGroup(replacing: .saveItem) {
            Button("Save Story") {
                // This will be handled by the current story view
                NotificationCenter.default.post(name: .saveCurrentStory, object: nil)
            }
            .keyboardShortcut("s", modifiers: .command)
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let newStory = Notification.Name("newStory")
    static let showSavedStories = Notification.Name("showSavedStories")
    static let saveCurrentStory = Notification.Name("saveCurrentStory")
}
