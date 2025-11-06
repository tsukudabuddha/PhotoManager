//
//  DirectoryValidator.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

struct DirectoryValidator {
  /// Checks if two directories are the same or if one is nested within the other
  /// - Parameters:
  ///   - source: The source directory URL
  ///   - destination: The destination directory URL
  /// - Returns: True if directories overlap (same or nested), false otherwise
  static func areDirectoriesOverlapping(source: URL, destination: URL) -> Bool {
    let sourcePath = source.standardizedFileURL.path
    let destPath = destination.standardizedFileURL.path

    // Check if they're the same directory
    if sourcePath == destPath {
      return true
    }

    // Check if destination is inside source
    if destPath.hasPrefix(sourcePath + "/") {
      return true
    }

    // Check if source is inside destination
    if sourcePath.hasPrefix(destPath + "/") {
      return true
    }

    return false
  }
}
