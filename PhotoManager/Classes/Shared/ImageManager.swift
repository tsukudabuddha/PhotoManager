//
//  ImageManager.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/19/22.
//

import Combine
import SwiftUI
import CoreGraphics

/// Coordinator class that manages image operations using specialized services
/// This class serves as a facade to maintain compatibility with existing ViewModels
class ImageManager: ObservableObject {
  @Published var total: Int = 0 // Used for quick import loading

  var imagesForReview: [ReviewImageData] = []

  private let imageLoader: ImageLoader
  private let imageSaver: ImageSaver
  private let fileSystemService: FileSystemService

  init(
    imageLoader: ImageLoader = ImageLoader(),
    imageSaver: ImageSaver = ImageSaver(),
    fileSystemService: FileSystemService = FileSystemService()
  ) {
    self.imageLoader = imageLoader
    self.imageSaver = imageSaver
    self.fileSystemService = fileSystemService
  }

  // MARK: - Image Loading

  func loadImagesForReview(from url: URL) throws {
    imagesForReview = try imageLoader.loadImagesForReview(from: url)
  }
  
  // MARK: - Image Saving

  func saveImage(
    from sourceImageUrl: URL,
    to photoLibraryUrl: URL,
    fileType: FileType,
    move: Bool,
    progressUpdateMethod: ((Int) -> Void)? = nil,
    completion: (() -> Void)? = nil
  ) throws {
    try imageSaver.saveImage(
      from: sourceImageUrl,
      to: photoLibraryUrl,
      fileType: fileType,
      move: move,
      progressUpdateMethod: progressUpdateMethod,
      completion: completion
    )
  }
  
  func saveImages(
    from sourceUrl: URL,
    to photoLibraryUrl: URL,
    fileType: FileType,
    move: Bool,
    progressUpdateMethod: @escaping (Int) -> Void,
    completion: (() -> Void)? = nil
  ) throws {
    total = try imageSaver.saveImages(
      from: sourceUrl,
      to: photoLibraryUrl,
      fileType: fileType,
      move: move,
      progressUpdateMethod: progressUpdateMethod,
      completion: completion
    )
  }
}
