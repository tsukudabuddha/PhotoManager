//
//  ImportView.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/20/22.
//

import SwiftUI

struct ImportView: View {
  @StateObject private var model = ImportViewModel(imageManager: ImageManager())

  var body: some View {
    VStack() {
      Spacer()
      // MARK: Input
      Section {
        VStack(alignment: .trailing) {
            let isDisabled = model.selectedDrive == nil
            Picker("SD Card Drive:", selection: $model.selectedDrive) { // Image Source
              ForEach(model.availableDrives, id: \.self) {
                Text($0.path).tag($0 as URL?)
              }
            }
            .disabled(isDisabled)
            if isDisabled {
              HStack {
                Text("There are no attached drives")
                  .foregroundColor(.red)
                Button("Refresh", action: model.refreshVolumes)
              }
              
            }
            destinationSelector
            if model.directoriesOverlap {
              Text("⚠️ Source and destination cannot be the same or overlapping")
                .foregroundColor(.red)
                .font(.caption)
            }
        }.fixedSize(horizontal: true, vertical: false)
      }
      .onAppear {
        model.updateImportButtonState()
      }
      Spacer()
      
      // MARK: Buttons
      Button("Import JPEG Only", action: model.importJPEG)
        .disabled(model.importButtonsAreDisabled)
      Button("Import RAW Only", action: model.importRAW)
        .disabled(model.importButtonsAreDisabled)
      Button("Import All Images", action: model.importAll)
        .disabled(model.importButtonsAreDisabled)
      Button("Import All Videos", action: model.importVideo)
        .disabled(model.importButtonsAreDisabled)
      Spacer()
      Spacer()
    }
    .padding(EdgeInsets(
      top: 50,
      leading: 50,
      bottom: 50,
      trailing: 50))
    .frame(width: 800, height: 600, alignment: .center)
    .blur(radius: model.isLoading ? 5 : 0)
    .overlay(loadingOverlay)
    .alert("Congrats!", isPresented: $model.isPresentingCongratsAlert) {
      Button("OK", role: .cancel) { }
    }
    .alert(isPresented: $model.isPresentingErrorAlert) {
      Alert(
        title: Text("An error has occurred"),
        message: Text(model.errorText ?? ""),
        dismissButton: .default(Text("Got it!"))
      )
    }
    
  }
  
  @ViewBuilder private var loadingOverlay: some View {
    if model.isLoading && model.progress <= model.imageManager.total {
      VStack {
        ProgressView("Importing...", value: CGFloat(model.progress), total: CGFloat(model.imageManager.total))
        HStack {
          Text("\(model.progress)/\(model.imageManager.total)")
          Spacer()
        }
        
      }
    }
  }

  @ViewBuilder private var destinationSelector: some View {
    HStack { // Image Destination
      HStack {
        Text("Photo Library:")
          .bold()
        Text(model.destinationDirectory?.path ?? "Select your image folder")
      }
      Button("Select", action: { model.openPanel(for: .destination) })
    }
  }
}
