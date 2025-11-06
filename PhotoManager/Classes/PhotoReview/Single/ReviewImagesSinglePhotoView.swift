//
//  ReviewImagesSinglePhotoView.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/19/22.
//

import AppKit
import Combine
import SwiftUI

struct ReviewImagesSinglePhotoView: View {
  @ObservedObject var model: PhotoReviewSingleModel
  let window = NSApplication.shared.windows.first
  let handleBackPress: () -> Void

  @State var isModalPresented: Bool = false

  init?(images: [ReviewImageData], destinationDirectory: URL, handleBackPress: @escaping () -> Void) {
    self.model = PhotoReviewSingleModel(images: images, destinationDirectory: destinationDirectory)
    self.handleBackPress = handleBackPress
  }
  
  var body: some View {
    VStack(spacing: 12) {
      HStack {
        Button("Back", action: handleBackPress)
        Spacer()
        Button("Save Images") {
          self.isModalPresented = true
        }
        .sheet(isPresented: $isModalPresented) {
          SaveModalView(
            moveAction: model.handleMovePhotos,
            copyAction: model.handleSavePhotos,
            closeAction: {
              model.resetSaveState()
              self.isModalPresented = false
            },
            isSaving: model.isSaving,
            isPresented: $isModalPresented,
            progress: model.progress,
            totalCount: model.images.progressTotalCount,
            errorMessage: model.saveErrorMessage
          )
        }
      }
      if let nsImage = model.imageData.image, let window = window {
        HStack {
          Image(nsImage: nsImage)
            .resizable()
            .scaledToFit()
            .background(KeyEventHandling(keyPressHandler: model.keyPressHandler))
            
          SidePropertiesView(imageData: model.imageData, index: model.index, count: model.images.count, update: model.updateImageData)
        }
        .frame(minWidth: window.frame.width * 0.6, maxWidth: window.frame.width * 0.8, minHeight: window.frame.height * 0.6, maxHeight: window.frame.height * 0.8)
        BottomPropertiesView(imageData: model.imageData, index: model.index, count: model.images.count)
      }
    }
    .padding(EdgeInsets(top: 32, leading: 16, bottom: 32, trailing: 16))
  }
}

fileprivate extension Array where Element == ReviewImageData {
  var progressTotalCount: CGFloat {
    var count = 0
    for image in self {
      // Only count if both the flag is true AND the URL exists
      if image.keepJPG && image.jpgURL != nil {
        count += 1
      }

      if image.keepRAW && image.rawURL != nil {
        count += 1
      }
    }
    print("total progress count: \(count)")
    return CGFloat(count)
  }
}


