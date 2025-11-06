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

@MainActor
class PhotoReviewSingleModel: ObservableObject {
  @Published var index: Int = 0
  var imageData: ReviewImageData {
    return images[index]
  }
  
  @Published var images: [ReviewImageData]
  @Published var progress: CGFloat = 0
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

  // MARK: KeyPressHandler
  func keyPressHandler(keyCode: UInt16) {
    switch(keyCode) {
    case 6: // Z - toggle keep jpg
      images[index].keepJPG = !imageData.keepJPG
    case 7: // X - keep both
      images[index].keepJPG = true
      images[index].keepRAW = true
    case 8: // C - toggle keep raw
      images[index].keepRAW = !imageData.keepRAW
    case 49: // Space - next
      nextPhoto()
    case 123: // Left Arrow - prev
      previousPhoto()
    case 124: // Right Arrow - next
      nextPhoto()
    default:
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

  private func savePhotos(move: Bool = false, isPhotoManagerDirectory: Bool) async {
    // Reset progress and start saving
    progress = 0
    saveErrorMessage = nil
    isSaving = true

    // Defensive check: validate that source images aren't in the destination directory
    // This should be caught at the home screen, but check as a safety measure
    if let firstImage = images.first {
      if let jpgURL = firstImage.jpgURL, DirectoryValidator.areDirectoriesOverlapping(source: jpgURL.deletingLastPathComponent(), destination: destinationDirectory) {
        saveErrorMessage = "Cannot save: Source and destination directories are the same or overlapping."
        return
      }
      if let rawURL = firstImage.rawURL, DirectoryValidator.areDirectoriesOverlapping(source: rawURL.deletingLastPathComponent(), destination: destinationDirectory) {
        saveErrorMessage = "Cannot save: Source and destination directories are the same or overlapping."
        return
      }
    }

    // Perform saves on background queue
    await withTaskGroup(of: Void.self) { group in
      for image in images {
        if image.keepRAW, let rawURL = image.rawURL {
          group.addTask {
            // Perform the save operation on a background thread
            do {
              try self.imageManager.saveImage(from: rawURL, to: self.destinationDirectory, fileType: .raw, move: move)
            } catch let error as AppError {
              await MainActor.run {
                self.saveErrorMessage = error.localizedDescription
              }
            } catch {
              await MainActor.run {
                self.saveErrorMessage = "Failed to save RAW image: \(error.localizedDescription)"
              }
            }

            // Update progress on main thread
            await MainActor.run {
              self.progress += 1
            }
          }
        }

        if image.keepJPG, let jpgURL = image.jpgURL {
          group.addTask {
            // Perform the save operation on a background thread
            do {
              try self.imageManager.saveImage(from: jpgURL, to: self.destinationDirectory, fileType: .jpg, move: move)
            } catch let error as AppError {
              await MainActor.run {
                self.saveErrorMessage = error.localizedDescription
              }
            } catch {
              await MainActor.run {
                self.saveErrorMessage = "Failed to save JPEG image: \(error.localizedDescription)"
              }
            }

            // Update progress on main thread
            await MainActor.run {
              self.progress += 1
            }
          }
        }
      }

      // Wait for all tasks to complete
      await group.waitForAll()
    }

    // All saves complete - keep modal open to show completion message
    // User will click "Close" button to dismiss
  }
}
