//
//  FileManagerService.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import Foundation

protocol FileManagerServiceProtocol {
    func saveStory(_ story: Story) async throws
    func loadAllStories() async throws -> [Story]
    func deleteStory(withId id: UUID) async throws
    func getStoriesDirectoryURL() throws -> URL
}

class FileManagerService: FileManagerServiceProtocol {
    private let fileManager = FileManager.default
    
    /// Get the app's Documents directory URL for storing stories
    func getStoriesDirectoryURL() throws -> URL {
        let documentsURL = try fileManager.url(for: .documentDirectory,
                                            in: .userDomainMask,
                                            appropriateFor: nil,
                                            create: false)
        let storiesURL = documentsURL.appendingPathComponent("TwinkleTomeStories")
        
        print("DEBUG: Documents directory: \(documentsURL.path)")
        print("DEBUG: Stories directory: \(storiesURL.path)")
        
        // Create the directory if it doesn't exist
        if !fileManager.fileExists(atPath: storiesURL.path) {
            print("DEBUG: Stories directory doesn't exist, creating...")
            try fileManager.createDirectory(at: storiesURL,
                                          withIntermediateDirectories: true,
                                          attributes: nil)
        } else {
            print("DEBUG: Stories directory exists")
        }
        
        return storiesURL
    }
    
    /// Save a story to the Documents directory as JSON
    func saveStory(_ story: Story) async throws {
        let storiesDirectory = try getStoriesDirectoryURL()
        let fileName = "\(story.id.uuidString).json"
        let fileURL = storiesDirectory.appendingPathComponent(fileName)
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        let jsonData = try encoder.encode(story)
        try jsonData.write(to: fileURL)
    }
    
    /// Load all saved stories from the Documents directory
    func loadAllStories() async throws -> [Story] {
        let storiesDirectory = try getStoriesDirectoryURL()
        print("DEBUG: Loading stories from: \(storiesDirectory.path)")
        
        let fileURLs = try fileManager.contentsOfDirectory(at: storiesDirectory,
                                                         includingPropertiesForKeys: nil,
                                                         options: .skipsHiddenFiles)
        
        print("DEBUG: Found \(fileURLs.count) files in stories directory")
        for fileURL in fileURLs {
            print("DEBUG: File: \(fileURL.lastPathComponent)")
        }
        
        var stories: [Story] = []
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        for fileURL in fileURLs where fileURL.pathExtension == "json" {
            do {
                print("DEBUG: Loading story from: \(fileURL.lastPathComponent)")
                let jsonData = try Data(contentsOf: fileURL)
                let story = try decoder.decode(Story.self, from: jsonData)
                print("DEBUG: Successfully loaded story: \(story.id.uuidString) - \(story.displayTitle)")
                stories.append(story)
            } catch {
                print("ERROR: Failed to load story from \(fileURL.lastPathComponent): \(error)")
                // Continue loading other stories even if one fails
            }
        }
        
        print("DEBUG: Total stories loaded: \(stories.count)")
        // Sort by creation date, newest first
        return stories.sorted { $0.createdDate > $1.createdDate }
    }
    
    /// Delete a story by its ID
    func deleteStory(withId id: UUID) async throws {
        let storiesDirectory = try getStoriesDirectoryURL()
        let fileName = "\(id.uuidString).json"
        let fileURL = storiesDirectory.appendingPathComponent(fileName)
        
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        } else {
            throw FileManagerError.storyNotFound
        }
    }
}

// MARK: - Custom Errors
enum FileManagerError: LocalizedError {
    case storyNotFound
    case permissionDenied
    case diskSpaceFull
    case corruptedData
    
    var errorDescription: String? {
        switch self {
        case .storyNotFound:
            return "The story could not be found."
        case .permissionDenied:
            return "Permission denied. Cannot access the stories folder."
        case .diskSpaceFull:
            return "Not enough disk space to save the story."
        case .corruptedData:
            return "The story data is corrupted and cannot be loaded."
        }
    }
}

// MARK: - Mock Service for Testing
class MockFileManagerService: FileManagerServiceProtocol {
    private var stories: [Story] = []
    
    func saveStory(_ story: Story) async throws {
        // Remove existing story with same ID if it exists
        stories.removeAll { $0.id == story.id }
        stories.append(story)
    }
    
    func loadAllStories() async throws -> [Story] {
        return stories.sorted { $0.createdDate > $1.createdDate }
    }
    
    func deleteStory(withId id: UUID) async throws {
        if let index = stories.firstIndex(where: { $0.id == id }) {
            stories.remove(at: index)
        } else {
            throw FileManagerError.storyNotFound
        }
    }
    
    func getStoriesDirectoryURL() throws -> URL {
        return URL(fileURLWithPath: "/tmp/TwinkleTomeStories")
    }
}