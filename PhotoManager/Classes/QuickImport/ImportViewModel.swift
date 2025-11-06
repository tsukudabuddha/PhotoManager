//
//  ImportViewModel.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/20/22.
//

import Combine
import SwiftUI

@MainActor
class ImportViewModel: ObservableObject {
  let userDefaults = UserDefaults.standard
  @ObservedObject var imageManager: ImageManager
  @Published var sourceDirectory: URL? = nil {
    didSet {
      updateImportButtonState()
    }
  }
  @Published var destinationDirectory: URL? {
    didSet {
      updateImportButtonState()
    }
  }
  @Published var importButtonsAreDisabled: Bool = true
  @Published var isPresentingCongratsAlert: Bool = false
  @Published var isPresentingErrorAlert: Bool = false
  @Published var directoriesOverlap: Bool = false
  var errorText: String?
  @Published var isLoading: Bool = false
  @Published var progress: Int = 0
  var mountedVolumes: [URL] {
    return fileManager.mountedVolumeURLs(includingResourceValuesForKeys: [.volumeIsRemovableKey, .isVolumeKey, .volumeIsRootFileSystemKey], options: .skipHiddenVolumes) ?? []
  }
  
  var availableDrives: [URL]
  @Published var selectedDrive: URL?
  
  var fileManager: FileManager = FileManager.default

  init(imageManager: ImageManager) {
    self.imageManager = imageManager
    let mountedVolumes = fileManager.mountedVolumeURLs(includingResourceValuesForKeys: [.volumeIsRemovableKey, .isVolumeKey, .volumeIsRootFileSystemKey], options: .skipHiddenVolumes) ?? []
    self.availableDrives = mountedVolumes.filter { $0.absoluteString != "file:///" } // Only show removable drives
    self.selectedDrive = availableDrives.first
    self.destinationDirectory = URL(string: (userDefaults.object(forKey: "defaultImageFolder") as? String) ?? "")
    updateImportButtonState()
  }
  
  func openPanel(for directory: DirectoryType) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    
    if panel.runModal() == .OK {
      guard let url = panel.url else { return }
      
      switch directory {
      case .source:
        sourceDirectory = url
      case .destination:
        destinationDirectory = url
        userDefaults.set(url.absoluteString, forKey: "defaultImageFolder")
      }
      
    }
  }
  
  func updateImportButtonState() {
    let hasSource = sourceDirectory != nil || selectedDrive != nil
    let hasDestination = destinationDirectory != nil

    // Check if source and destination are the same or overlapping
    directoriesOverlap = false
    if hasSource && hasDestination {
      let source = selectedDrive ?? sourceDirectory!
      let destination = destinationDirectory!

      if DirectoryValidator.areDirectoriesOverlapping(source: source, destination: destination) {
        directoriesOverlap = true
        importButtonsAreDisabled = true
        return
      }
    }

    importButtonsAreDisabled = !hasSource || !hasDestination
  }

  func refreshVolumes() {
    availableDrives = mountedVolumes.filter { $0.absoluteString != "file:///" }
    selectedDrive = availableDrives.first
  }
  
  func importJPEG() {
    Task {
      await importImages(fileType: .jpg)
    }
  }

  func importRAW() {
    Task {
      await importImages(fileType: .raw)
    }
  }

  func importVideo() {
    Task {
      await importImages(fileType: .video)
    }
  }

  func importAll() {
    Task {
      await importImages(fileType: .all)
    }
  }
  
  // MARK: Helpers
  private func importImages(fileType: FileType) async {
    guard let destinationDirectory = destinationDirectory else {
      errorText = "Missing destination directory"
      isPresentingErrorAlert = true
      return
    }

    let from: URL
    if let selectedDrive = selectedDrive {
      from = selectedDrive
    } else if let sourceDirectory = sourceDirectory {
      from = sourceDirectory
    } else {
      errorText = "Missing source directory"
      isPresentingErrorAlert = true
      return
    }

    // Validate directories don't overlap
    if DirectoryValidator.areDirectoriesOverlapping(source: from, destination: destinationDirectory) {
      errorText = "Cannot import: Source and destination directories are the same or overlapping. This would cause files to be overwritten or deleted. Please select a different destination directory."
      isPresentingErrorAlert = true
      return
    }

    isLoading = true

    // Perform import on background thread
    await Task.detached(priority: .userInitiated) {
      do {
        try self.imageManager.saveImages(
          from: from,
          to: destinationDirectory,
          fileType: fileType,
          move: false, // TODO: Allow user to choose
          progressUpdateMethod: { progressIncrement in
            Task { @MainActor in
              self.progress += progressIncrement
            }
          },
          completion: nil
        )

        // Update UI on main thread
        await MainActor.run {
          self.isPresentingCongratsAlert = true
          self.isLoading = false
          self.progress = 0
        }
      } catch {
        await MainActor.run {
          self.errorText = "Import failed: \(error.localizedDescription)"
          self.isPresentingErrorAlert = true
          self.isLoading = false
          self.progress = 0
        }
      }
    }.value
  }
}
