//
//  ImportViewModel.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/20/22.
//

import Combine
import SwiftUI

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
//  @Published var storeRAWSeperately: Bool = true
  var errorText: String?
  @Published var isLoading: Bool = false
  @Published var progress: Int = 0
  var mountedVolumes: [URL] {
    return fileManager.mountedVolumeURLs(includingResourceValuesForKeys: [.volumeIsRemovableKey, .isVolumeKey, .volumeIsRootFileSystemKey], options: .skipHiddenVolumes) ?? []
  }
  
  var availableDrives: [URL]
  @Published var selectedDrive: URL?
  
  var fileManager: FileManager = FileManager.default
  
  // MARK: Observers
  var selectDirectoryObserver: AnyCancellable?
  
  init(imageManager: ImageManager) {
    self.imageManager = imageManager
    let mountedVolumes = fileManager.mountedVolumeURLs(includingResourceValuesForKeys: [.volumeIsRemovableKey, .isVolumeKey, .volumeIsRootFileSystemKey], options: .skipHiddenVolumes) ?? []
    self.availableDrives = mountedVolumes.filter { $0.absoluteString != "file:///" } // Only show removable drives
    self.selectedDrive = availableDrives.first
    self.destinationDirectory = URL(string: (userDefaults.object(forKey: "defaultImageFolder") as? String) ?? "")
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

      if areDirectoriesOverlapping(source: source, destination: destination) {
        directoriesOverlap = true
        importButtonsAreDisabled = true
        return
      }
    }

    importButtonsAreDisabled = !hasSource || !hasDestination
  }

  private func areDirectoriesOverlapping(source: URL, destination: URL) -> Bool {
    let sourcePath = source.standardizedFileURL.path
    let destPath = destination.standardizedFileURL.path

    // Check if they're the same directory
    if sourcePath == destPath {
      return true
    }

    // Check if destination is inside source (e.g., importing from /SD to /SD/Library)
    if destPath.hasPrefix(sourcePath + "/") {
      return true
    }

    // Check if source is inside destination (e.g., importing from /Library/2024 to /Library)
    if sourcePath.hasPrefix(destPath + "/") {
      return true
    }

    return false
  }
  
  func refreshVolumes() {
    availableDrives = mountedVolumes.filter { $0.absoluteString != "file:///" }
    selectedDrive = availableDrives.first
  }
  
  func importJPEG() {
    importImages(fileType: .jpg)
  }
  
  func importRAW() {
    importImages(fileType: .raw)
  }
  
  func importVideo() {
    importImages(fileType: .video)
  }
  
  func importAll() {
    importImages(fileType: .all)
  }
  
  // MARK: Helpers
  private func importImages(fileType: FileType) {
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
    if areDirectoriesOverlapping(source: from, destination: destinationDirectory) {
      errorText = "Cannot import: Source and destination directories are the same or overlapping. This would cause files to be overwritten or deleted. Please select a different destination directory."
      isPresentingErrorAlert = true
      return
    }

    isLoading = true
    DispatchQueue.global(qos: .background).async {
      // TODO: Handle errors
      try? self.imageManager.saveImages(
        from: from,
        to: destinationDirectory,
        fileType: fileType,
        move: false,// TODO: Allow user to choose
        progressUpdateMethod: { progressIncrement in
          DispatchQueue.main.async {
            self.progress += progressIncrement
          }
        },
        completion: { [weak self] in
          DispatchQueue.main.async {
            self?.isPresentingCongratsAlert = true
            self?.isLoading = false
            self?.progress = 0
          }
        })
    }

  }
}
