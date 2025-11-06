//
//  AllPhotosViewModel.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/19/22.
//

import SwiftUI

@MainActor
class PhotoReviewHomeModel: ObservableObject {
  @Published var destinationDirectory: URL? = nil {
    didSet {
      updateValidation()
    }
  }
  @Published var imageManager = ImageManager()
  @Published var directoriesOverlap: Bool = false
  @Published var errorMessage: String?

  let userDefaults = UserDefaults.standard

  @Published var sourceDirectory: URL? = nil {
    didSet {
      if let directory = sourceDirectory {
        do {
          try imageManager.loadImagesForReview(from: directory)
          images = imageManager.imagesForReview.sorted(by: { $0.metadata.date < $1.metadata.date })
          errorMessage = nil
        } catch let error as AppError {
          errorMessage = error.localizedDescription
          images = []
        } catch {
          errorMessage = "Failed to load images: \(error.localizedDescription)"
          images = []
        }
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

  private func updateValidation() {
    guard let source = sourceDirectory, let destination = destinationDirectory else {
      directoriesOverlap = false
      return
    }

    directoriesOverlap = DirectoryValidator.areDirectoriesOverlapping(source: source, destination: destination)
  }
}
