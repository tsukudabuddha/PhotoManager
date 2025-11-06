//
//  AppError.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

/// Centralized error type for the PhotoManager application
enum AppError: LocalizedError {
  // Image Loading Errors
  case directoryNotAccessible(URL)
  case noValidImageUrl
  case unableToLoadDate
  case imageLoadingFailed(String)

  // Image Saving Errors
  case unableToReadSourceDirectory(URL)
  case metadataExtractionFailed(URL)
  case fileCopyFailed(source: URL, destination: URL)
  case fileMoveFailed(source: URL, destination: URL)

  // File System Errors
  case directoryCreationFailed(URL)
  case invalidPath(String)

  // Validation Errors
  case directoriesOverlap(source: URL, destination: URL)
  case missingSourceDirectory
  case missingDestinationDirectory

  // General Errors
  case unknown(Error)

  var errorDescription: String? {
    switch self {
    // Image Loading
    case .directoryNotAccessible(let url):
      return "Cannot access directory: \(url.path)"
    case .noValidImageUrl:
      return "No valid image files found"
    case .unableToLoadDate:
      return "Unable to extract date from image metadata"
    case .imageLoadingFailed(let reason):
      return "Image loading failed: \(reason)"

    // Image Saving
    case .unableToReadSourceDirectory(let url):
      return "Cannot read source directory: \(url.path)"
    case .metadataExtractionFailed(let url):
      return "Failed to extract metadata from: \(url.lastPathComponent)"
    case .fileCopyFailed(let source, let destination):
      return "Failed to copy \(source.lastPathComponent) to \(destination.path)"
    case .fileMoveFailed(let source, let destination):
      return "Failed to move \(source.lastPathComponent) to \(destination.path)"

    // File System
    case .directoryCreationFailed(let url):
      return "Failed to create directory: \(url.path)"
    case .invalidPath(let path):
      return "Invalid path: \(path)"

    // Validation
    case .directoriesOverlap(let source, let destination):
      return "Source (\(source.path)) and destination (\(destination.path)) directories overlap. This could cause data loss."
    case .missingSourceDirectory:
      return "Please select a source directory"
    case .missingDestinationDirectory:
      return "Please select a destination directory"

    // General
    case .unknown(let error):
      return "Unexpected error: \(error.localizedDescription)"
    }
  }

  var recoverySuggestion: String? {
    switch self {
    case .directoryNotAccessible, .unableToReadSourceDirectory:
      return "Please check that the directory exists and you have permission to access it."
    case .directoriesOverlap:
      return "Please select a different destination directory that is not inside the source directory."
    case .metadataExtractionFailed:
      return "This image may be corrupted or in an unsupported format."
    case .fileCopyFailed, .fileMoveFailed:
      return "Check that you have sufficient disk space and write permissions."
    case .missingSourceDirectory, .missingDestinationDirectory:
      return "Use the 'Select' button to choose a directory."
    default:
      return nil
    }
  }
}
