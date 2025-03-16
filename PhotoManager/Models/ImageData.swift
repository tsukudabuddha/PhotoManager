//
//  ImageData.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 5/19/22.
//

import Foundation
import SwiftUI

class ImageData: Identifiable {
  let id: UUID
  var image: NSImage? {
    return NSImage(byReferencingFile: path)
  }
  let path: String
  let date: Date
  
  init(path: String, id: UUID = UUID(), date: Date) {
    self.id = id
    self.path = path
    self.date = date
  }
}
