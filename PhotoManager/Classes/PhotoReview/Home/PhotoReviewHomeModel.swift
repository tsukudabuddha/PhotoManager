//
//  AllPhotosViewModel.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/19/22.
//

import SwiftUI

class PhotoReviewHomeModel: ObservableObject {
  @Published var destinationDirectory: URL? = nil {
    didSet {
      updateValidation()
    }
  }
  @Published var imageManager = ImageManager()
  @Published var index = 0
  @Published var selectedImage: Image?
  @Published var selectedImageData: ImageData?
  @Published var directoriesOverlap: Bool = false

  let userDefaults = UserDefaults.standard

  // TODO: Move this to a DirectoryManager or something + reuse
  @Published var sourceDirectory: URL? = nil {
    didSet {
      if let directory = sourceDirectory {
//        imageManager.loadImages(from: directory, fileType: .jpg)
        // TODO: Handle errors in the UI
        try? imageManager.loadImagesForReview(from: directory)
        images = imageManager.imagesForReview.sorted(by: { $0.metadata.date < $1.metadata.date })
      }
      updateValidation()
    }
  }
  
  
  
  func openPanel(type: DirectoryType) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    
    if panel.runModal() == .OK {
      guard let url = panel.url else { return }
      switch type {
      case .source:
        sourceDirectory = url
        userDefaults.set(url.absoluteString, forKey: UserDefaultKeys.reviewSourceDirectory.rawValue)
      case .destination:
        destinationDirectory = url
        userDefaults.set(url.absoluteString, forKey: UserDefaultKeys.reviewDestinationDirectory.rawValue)
      }
      
    }
  }
  
  let height: CGFloat = 150
  var images: [ReviewImageData]
  
  init(images: [ReviewImageData]) {
    self.images = images
    self.destinationDirectory = URL(string: (userDefaults.object(forKey: UserDefaultKeys.reviewDestinationDirectory.rawValue) as? String) ?? "")
    self.sourceDirectory = URL(string: (userDefaults.object(forKey: UserDefaultKeys.reviewSourceDirectory.rawValue) as? String) ?? "")
    // Validate on init in case persisted directories overlap
    updateValidation()
  }
  
  func handleImageTap(_ imageData: ImageData) {
    self.selectedImageData = imageData
    guard let image = imageData.image else { return } // TODO: Show error
    self.selectedImage = Image(nsImage: image)
  }

  private func updateValidation() {
    guard let source = sourceDirectory, let destination = destinationDirectory else {
      directoriesOverlap = false
      return
    }

    directoriesOverlap = areDirectoriesOverlapping(source: source, destination: destination)
  }

  private func areDirectoriesOverlapping(source: URL, destination: URL) -> Bool {
    let sourcePath = source.standardizedFileURL.path
    let destPath = destination.standardizedFileURL.path

    // Check if they're the same directory
    if sourcePath == destPath {
      return true
    }

    // Check if destination is inside source (e.g., reviewing from /SD and saving to /SD/Library)
    if destPath.hasPrefix(sourcePath + "/") {
      return true
    }

    // Check if source is inside destination (e.g., reviewing from /Library/2024 and saving to /Library)
    if sourcePath.hasPrefix(destPath + "/") {
      return true
    }

    return false
  }
}
