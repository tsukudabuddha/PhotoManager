//
//  SaveModalView.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 1/9/23.
//

import SwiftUI

struct SaveModalView: View {
  var moveAction: (Bool) -> Void
  var copyAction: (Bool) -> Void
  var closeAction: () -> Void
  @State var isPhotoManagerDirectory = false // sd card v photomanager directory (/raw/ vs /all)

  let isSaving: Bool
  @Binding var isPresented: Bool
  let progress: CGFloat
  let totalCount: CGFloat
  let errorMessage: String?
  
  var body: some View {
    VStack(spacing: 16) {
      if let errorMessage = errorMessage {
        VStack(spacing: 12) {
          Text("Error")
            .font(.headline)
            .foregroundColor(.red)
          Text(errorMessage)
            .font(.body)
            .multilineTextAlignment(.center)
            .padding()
          Button("Close") {
            closeAction()
          }
        }
        .frame(minWidth: 350, minHeight: 150)
      } else if isSaving {
        VStack(spacing: 12) {
          if progress < totalCount {
            Text("Saving Images...")
              .font(.headline)
            ProgressView(value: progress, total: totalCount)
              .progressViewStyle(.linear)
              .frame(width: 300)
            Text("\(Int(progress)) of \(Int(totalCount)) saved")
              .font(.caption)
              .foregroundColor(.secondary)
          } else {
            Text("Saving Complete!")
              .font(.headline)
              .foregroundColor(.green)
            Text("All \(Int(totalCount)) images have been saved")
              .font(.caption)
              .foregroundColor(.secondary)
            Button("Close") {
              closeAction()
            }
            .padding(.top, 8)
          }
        }
        .frame(minWidth: 350, minHeight: 150)
      } else {
        HStack {
          // Exit Button
          Button("Exit", action: closeAction)
          // Text
          VStack(alignment: .leading) {
            Text("Save your images")
              .font(.title)
            Text("Do you want to move the files from your SD card? Or did you want to copy them?")
            // TODO: Make this automatic -- e.g. check for where the raw image is stored
            Toggle("Check this box if you're reviewing images that have been imported by PhotoManager", isOn: $isPhotoManagerDirectory)
              .toggleStyle(.checkbox)
          }
        }
        Spacer(minLength: 24)
        HStack {
          Button("Move") {
            self.moveAction(isPhotoManagerDirectory)
          }
          Button("Copy") {
            self.copyAction(isPhotoManagerDirectory)
          }
        }
      }
    }.padding(32)
  }
}
