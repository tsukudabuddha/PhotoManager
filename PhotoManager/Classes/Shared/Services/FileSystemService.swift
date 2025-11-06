//
//  FileSystemService.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

/// Service responsible for file system operations
class FileSystemService {
  let fileManager: FileManager

  init(fileManager: FileManager = .default) {
    self.fileManager = fileManager
  }

  /// Recursively get all file URLs from a directory
  /// - Parameter directoryURL: The directory to search
  /// - Returns: Array of file URLs
  /// - Throws: FileSystemError if directory is not accessible
  func getAllFileURLs(fromDirectory directoryURL: URL) throws -> [URL] {
    var fileURLs = [URL]()

    // Verify the directory exists and is accessible
    guard let enumerator = fileManager.enumerator(
      at: directoryURL,
      includingPropertiesForKeys: [.isDirectoryKey],
      options: [.skipsHiddenFiles]
    ) else {
      throw FileSystemError.directoryNotAccessible(directoryURL)
    }

    // Enumerate all files
    for case let fileURL as URL in enumerator {
      // Use extension to check if it's a directory
      if !fileURL.isDirectory {
        fileURLs.append(fileURL)
      }
    }

    return fileURLs
  }

  /// Get immediate subfiles for a directory (non-recursive)
  /// - Parameter directory: The directory URL
  /// - Returns: Array of file URLs in the directory
  func findSubfiles(for directory: URL) -> [URL] {
    guard let subfileURLs = try? fileManager.contentsOfDirectory(
      at: directory,
      includingPropertiesForKeys: [.creationDateKey],
      options: .skipsHiddenFiles
    ) else {
      return []
    }
    return subfileURLs
  }

  /// Recursively find all subdirectories
  /// - Parameter url: The parent directory URL
  /// - Returns: Array of all subdirectory URLs
  func findAllSubDirectories(url: URL) -> [URL] {
    guard let subURLs = try? fileManager.contentsOfDirectory(
      at: url,
      includingPropertiesForKeys: [.creationDateKey],
      options: .skipsHiddenFiles
    ) else {
      return []
    }

    var subDirectories = [URL]()
    for url in subURLs {
      if url.isDirectory {
        subDirectories.append(contentsOf: findAllSubDirectories(url: url))
      }
    }
    return subURLs
  }

  /// Generate directory path components based on date (YYYY/MMM format)
  /// - Parameter date: The date to use for path generation
  /// - Returns: Array of path components [year, month]
  func directoryPathComponents(for date: Date) -> [String] {
    let dateFormatter = DateFormatter()
    var pathComponents = [String]()

    // Year
    dateFormatter.dateFormat = "yyyy"
    pathComponents.append(dateFormatter.string(from: date))

    // Month
    dateFormatter.dateFormat = "MMM"
    pathComponents.append(dateFormatter.string(from: date))

    return pathComponents
  }

  enum FileSystemError: Error {
    case directoryNotAccessible(URL)
  }
}
