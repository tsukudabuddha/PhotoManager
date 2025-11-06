//
//  ImageLoader.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

/// Service responsible for loading images for review
class ImageLoader {
  private let fileSystemService: FileSystemService

  init(fileSystemService: FileSystemService = FileSystemService()) {
    self.fileSystemService = fileSystemService
  }

  /// Load images from a directory for review, grouping RAW+JPEG pairs
  /// - Parameter url: The source directory URL
  /// - Returns: Array of ReviewImageData objects
  /// - Throws: ImageLoadingError if loading fails
  func loadImagesForReview(from url: URL) throws -> [ReviewImageData] {
    let allFileUrls = try fileSystemService.getAllFileURLs(fromDirectory: url)
    let sourceImageUrls = allFileUrls.filter { FileType.isValidImageFile(url: $0, fileType: .all) }

    return try imagesForReview(from: sourceImageUrls)
  }

  // MARK: - Private Helpers

  /// Group RAW and JPEG files by filename and create ReviewImageData objects
  /// - Parameter sourceImageUrls: Array of source image URLs
  /// - Returns: Array of ReviewImageData objects
  /// - Throws: ImageLoadingError if processing fails
  private func imagesForReview(from sourceImageUrls: [URL]) throws -> [ReviewImageData] {
    // Group urls by name (to group raw + jpeg images)
    let rawImageUrls = sourceImageUrls.filter { FileType.isValidImageFile(url: $0, fileType: .raw) }
    let jpgImageUrls = sourceImageUrls.filter { FileType.isValidImageFile(url: $0, fileType: .jpg) }

    // TODO: Make sure everything has file extension of length 3 or else this will cause issues
    let allFileNamesWithPossibleDuplicates = sourceImageUrls.map { $0.lastPathComponent.dropLast(4) }
    let allFileNames = Set(allFileNamesWithPossibleDuplicates.map { String($0) })

    var images: [ReviewImageData] = []
    for fileName in allFileNames {
      let jpgUrl = jpgImageUrls.first { $0.lastPathComponent.dropLast(4) == fileName }
      let rawUrl = rawImageUrls.first { $0.lastPathComponent.dropLast(4) == fileName }

      guard jpgUrl != nil || rawUrl != nil else {
        throw ImageLoadingError.noValidUrl
      }

      let metadata = try MetadataExtractor(url: jpgUrl ?? rawUrl!).extractMetadata()
      guard let imageData = try? ReviewImageData(rawURL: rawUrl, jpgURL: jpgUrl, metadata: metadata) else {
        // TODO: Throw an error or log or something
        continue
      }
      images.append(imageData)
    }

    return images
  }

  enum ImageLoadingError: Error {
    case directoryNotAccessible(URL)
    case noValidUrl
    case unableToLoadDate
  }
}
