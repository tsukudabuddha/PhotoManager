//
//  SingleImageViewerModel.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 1/8/23.
//

import AppKit
import Combine
import Foundation
import SwiftUI

class PhotoReviewSingleModel: ObservableObject {
  @Published var index: Int = 0
  var imageData: ReviewImageData {
    return images[index]
  }
  
  @Published var images: [ReviewImageData]
  @Published var progress: CGFloat = 0
  @Published var isPhotoManagerDirectory = false
  @Published var updateImageData = false // Hack to force ui to update when imageData is updated (keepRaw/ keepJPG)
  var isVertical: Bool {
    guard let image = imageData.image else { return false }
    return image.size.width < image.size.height
  }
  
  @Published var isSaving: Bool = false
  @Published var saveErrorMessage: String?
  let imageManager = ImageManager()
  let destinationDirectory: URL

  init(images: [ReviewImageData], destinationDirectory: URL) {
    self.images = images
    self.destinationDirectory = destinationDirectory
  }

  func resetSaveState() {
    isSaving = false
    progress = 0
    saveErrorMessage = nil
  }

  private func areDirectoriesOverlapping(source: URL, destination: URL) -> Bool {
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
  
  
  // MARK: KeyPressHandler
  func keyPressHandler(keyCode: UInt16) {
    switch(keyCode) {
      //    case 3: // F
    case 6: // Z - toggle keep jpg
      images[index].keepJPG = !imageData.keepJPG
      updateImageData = !updateImageData
    case 7: // X - keep both
      images[index].keepJPG = true
      images[index].keepRAW = true
      updateImageData = !updateImageData
      //    case 38: // J
    case 8: // C - toggle keep raw
      images[index].keepRAW = !imageData.keepRAW
      updateImageData = !updateImageData
    case 49: // Space - next
      nextPhoto()
    case 123: // Left Arrow - prev
      previousPhoto()
    case 124: // Right Arrow - next
      nextPhoto()
    default:
      print(keyCode)
      return
    }
  }
  
  func nextPhoto() {
    index = index < images.count - 1 ? index + 1 : 0
  }
  
  func previousPhoto() {
    index = index > 0 ? index - 1 : images.count - 1
  }
  
  func handleMovePhotos(isPhotoManagerDirectory: Bool) {
    Task {
      await savePhotos(move: true, isPhotoManagerDirectory: isPhotoManagerDirectory)
    }
  }

  func handleSavePhotos(isPhotoManagerDirectory: Bool) {
    Task {
      await savePhotos(isPhotoManagerDirectory: isPhotoManagerDirectory)
    }
  }

  @MainActor
  private func savePhotos(move: Bool = false, isPhotoManagerDirectory: Bool) async {
    print("Saving photos - move: \(move) isPhotoManagerDirectory: \(isPhotoManagerDirectory)")

    // Reset progress and start saving
    progress = 0
    saveErrorMessage = nil
    isSaving = true

    // Validate that source images aren't in the destination directory
    for image in images {
      if let jpgURL = image.jpgURL, areDirectoriesOverlapping(source: jpgURL.deletingLastPathComponent(), destination: destinationDirectory) {
        saveErrorMessage = "Cannot save: Source images are in the destination directory. This would cause files to be overwritten or deleted. Please select a different destination directory."
        return
      }
      if let rawURL = image.rawURL, areDirectoriesOverlapping(source: rawURL.deletingLastPathComponent(), destination: destinationDirectory) {
        saveErrorMessage = "Cannot save: Source images are in the destination directory. This would cause files to be overwritten or deleted. Please select a different destination directory."
        return
      }
    }

    // Perform saves on background queue
    await withTaskGroup(of: Void.self) { group in
      for image in images {
        if image.keepRAW, let rawURL = image.rawURL {
          group.addTask {
            // Perform the save operation on a background thread
            try? self.imageManager.saveImage(from: rawURL, to: self.destinationDirectory, fileType: .raw, move: move)

            // Update progress on main thread
            await MainActor.run {
              self.progress += 1
              print("Saved RAW - progress: \(self.progress)")
            }
          }
        }

        if image.keepJPG, let jpgURL = image.jpgURL {
          group.addTask {
            // Perform the save operation on a background thread
            try? self.imageManager.saveImage(from: jpgURL, to: self.destinationDirectory, fileType: .jpg, move: move)

            // Update progress on main thread
            await MainActor.run {
              self.progress += 1
              print("Saved JPG - progress: \(self.progress)")
            }
          }
        }
      }

      // Wait for all tasks to complete
      await group.waitForAll()
    }

    // All saves complete - keep modal open to show completion message
    // User will click "Close" button to dismiss
    print("All saves complete - progress: \(progress)")
  }
}
