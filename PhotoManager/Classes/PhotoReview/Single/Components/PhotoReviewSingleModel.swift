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
  
  var isSaving: Bool
  let imageManager = ImageManager()
  let destinationDirectory: URL
  
  init(images: [ReviewImageData], destinationDirectory: URL, isSaving: Bool) {
    self.images = images
    self.destinationDirectory = destinationDirectory
    self.isSaving = isSaving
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
      savePhotos(move: true, isPhotoManagerDirectory: isPhotoManagerDirectory)
    }
  }
  
  func handleSavePhotos(isPhotoManagerDirectory: Bool) {
    Task {
      savePhotos(isPhotoManagerDirectory: isPhotoManagerDirectory)
    }
  }
  
  private func savePhotos(move: Bool = false, isPhotoManagerDirectory: Bool) {
    print("Saving photos - move: \(move) isPhotoManagerDirectory: \(isPhotoManagerDirectory)")
    DispatchQueue.main.async {
      self.progress = 0 // TODO: (atsu) receive(on:) or something
    }
    self.isSaving = true
    for image in images {
      if image.keepRAW, let rawURL = image.rawURL {
        // TODO: Handle errors
        try? imageManager.saveImage(from: rawURL, to: destinationDirectory, fileType: .raw, move: move) { num in
          DispatchQueue.main.async {
            self.progress += 1 // TODO: (atsu) receive(on:) or something
          }
          print("success: \(self.progress)")
        }
      }
      if image.keepJPG, let jpgURL = image.jpgURL {
        // TODO: Handle errors
        try? imageManager.saveImage(from: jpgURL, to: destinationDirectory, fileType: .jpg, move: move) { num in
          DispatchQueue.main.async {
            self.progress += 1 // TODO: (atsu) receive(on:) or something
          }
          print("success: \(self.progress)")
        }
      }
    }
    self.isSaving = false
    DispatchQueue.main.async {
      self.progress = 0 // TODO: (atsu) receive(on:) or something
    }
  }
}
