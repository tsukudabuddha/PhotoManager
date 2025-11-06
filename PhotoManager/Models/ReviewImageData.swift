//
//  ReviewImageData.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 3/15/25.
//
import AppKit
import Combine
import Foundation

class ReviewImageData: Identifiable, ObservableObject {
  let rawURL: URL?
  let jpgURL: URL?
  var image: NSImage? {
    if let url = jpgURL {
      return NSImage(contentsOf: url)
    } else if let url = rawURL {
      return NSImage(contentsOf: url)
    } else {
      return nil
    }

  }
  @Published var keepJPG: Bool
  @Published var keepRAW: Bool

  let metadata: PhotoMetadata
  var hasUsefulMetadata: Bool {
    return metadata.exifData != nil || metadata.tiffData != nil
  }
  
  enum Error: Swift.Error {
    case noImageURLProvided
  }
  
  init(rawURL: URL?,
        jpgURL: URL?,
        keepJPG: Bool = false,
        keepRAW: Bool = false,
        metadata: PhotoMetadata) throws {
    if jpgURL == nil && rawURL == nil {
      throw Error.noImageURLProvided
    }
    self.rawURL = rawURL
    self.jpgURL = jpgURL
    self.keepJPG = keepJPG
    self.keepRAW = keepRAW
    self.metadata = metadata
  }
}
