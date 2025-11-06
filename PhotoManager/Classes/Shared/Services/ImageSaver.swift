//
//  ImageSaver.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

/// Service responsible for saving and organizing images
class ImageSaver {
  private let fileManager: FileManager
  private let fileSystemService: FileSystemService

  var sourceImageUrls = [URL]()
  var destinationImagePaths = [String]()

  init(
    fileManager: FileManager = .default,
    fileSystemService: FileSystemService = FileSystemService()
  ) {
    self.fileManager = fileManager
    self.fileSystemService = fileSystemService
  }

  /// Save a single image to the photo library with date-based organization
  /// - Parameters:
  ///   - sourceImageUrl: Source image URL
  ///   - photoLibraryUrl: Destination photo library URL
  ///   - fileType: Type of file being saved
  ///   - move: Whether to move (true) or copy (false) the file
  ///   - progressUpdateMethod: Optional closure for progress updates
  ///   - completion: Optional completion closure
  /// - Throws: AppError if save operation fails
  func saveImage(
    from sourceImageUrl: URL,
    to photoLibraryUrl: URL,
    fileType: FileType,
    move: Bool,
    progressUpdateMethod: ((Int) -> Void)? = nil,
    completion: (() -> Void)? = nil
  ) throws {
    let fileName = sourceImageUrl.lastPathComponent
    let metadataExtractor = MetadataExtractor(url: sourceImageUrl)

    let date: Date
    do {
      date = try metadataExtractor.getPhotoDate()
    } catch {
      throw AppError.metadataExtractionFailed(sourceImageUrl)
    }

    // Add directory path components. E.g. /Photos -> /Photos/20XX/May
    var toURL = photoLibraryUrl
    if fileType == .video {
      toURL = toURL.appendingPathComponent("Videos")
    }
    for pathComponent in fileSystemService.directoryPathComponents(for: date) {
      toURL = toURL.appendingPathComponent(pathComponent)
    }

    let isRaw = (fileType == .raw || fileType == .all) && FileType.isRAWImage(url: sourceImageUrl)
    if isRaw {
      toURL = toURL.appendingPathComponent("Raw")
    }
    fileManager.createDirectoryIfNecessary(for: toURL)

    // Include the filename. E.g. /Photos/20XX/May -> /Photos/20XX/May/DSC0000.JPG
    toURL = toURL.appendingPathComponent(fileName)

    // Perform copy or move operation
    do {
      if move {
        try fileManager.moveItem(at: sourceImageUrl, to: toURL)
      } else {
        let success = fileManager.secureCopyItem(at: sourceImageUrl, to: toURL)
        if !success {
          throw AppError.fileCopyFailed(source: sourceImageUrl, destination: toURL)
        }
      }
    } catch {
      if move {
        throw AppError.fileMoveFailed(source: sourceImageUrl, destination: toURL)
      } else {
        throw AppError.fileCopyFailed(source: sourceImageUrl, destination: toURL)
      }
    }

    progressUpdateMethod?(0) // TODO: (atsu) remove int from update method
  }

  /// Batch save images from a source directory to photo library
  /// - Parameters:
  ///   - sourceUrl: Source directory URL
  ///   - photoLibraryUrl: Destination photo library URL
  ///   - fileType: Type of files to save
  ///   - move: Whether to move (true) or copy (false) files
  ///   - progressUpdateMethod: Closure for progress updates
  ///   - completion: Optional completion closure
  /// - Throws: AppError if batch save fails
  /// - Returns: Total number of images to be saved
  @discardableResult
  func saveImages(
    from sourceUrl: URL,
    to photoLibraryUrl: URL,
    fileType: FileType,
    move: Bool,
    progressUpdateMethod: @escaping (Int) -> Void,
    completion: (() -> Void)? = nil
  ) throws -> Int {
    guard let directoryUrls = try? fileManager.contentsOfDirectory(
      at: sourceUrl,
      includingPropertiesForKeys: nil,
      options: .skipsHiddenFiles
    ) else {
      throw AppError.unableToReadSourceDirectory(sourceUrl)
    }

    var subDirectories = [URL]()
    for url in directoryUrls {
      if url.isDirectory {
        subDirectories.append(contentsOf: fileSystemService.findAllSubDirectories(url: url))
      } else {
        subDirectories.append(url)
      }
    }

    var sourceImageUrls = [URL]()
    subDirectories.forEach { directory in
      let fileUrls = fileSystemService.findSubfiles(for: directory)
      sourceImageUrls.append(contentsOf: fileUrls)
    }
    sourceImageUrls = sourceImageUrls.filter { FileType.isValidImageFile(url: $0, fileType: fileType) }

    let total = sourceImageUrls.count

    for sourceImageURL in sourceImageUrls {
      progressUpdateMethod(sourceImageURL == sourceImageUrls.last ? 0 : 1) // Only add one if not on the last one
      try saveImage(from: sourceImageURL, to: photoLibraryUrl, fileType: fileType, move: move)
    }

    self.sourceImageUrls = sourceImageUrls
    completion?()

    return total
  }
}
