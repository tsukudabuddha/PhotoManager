//
//  EXIFData.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 3/15/25.
//

import Foundation
import ImageIO

typealias EXIFDictionary = [String: Any]

struct EXIFData {
  let shutterSpeed: Double?
  let iso: Int?
  let aperture: Double?
  let focalLength: Double?
  let dateString: String?
  
  init?(from dict: EXIFDictionary?) {
    guard let dict = dict else { return nil }
    
    shutterSpeed = dict[kCGImagePropertyExifExposureTime as String] as? Double
    iso = (dict[kCGImagePropertyExifISOSpeedRatings as String] as? [Int])?.first
    aperture = dict[kCGImagePropertyExifFNumber as String] as? Double
    focalLength = dict[kCGImagePropertyExifFocalLength as String] as? Double
    dateString = dict[kCGImagePropertyExifDateTimeOriginal as String] as? String
    
    if shutterSpeed == nil &&
        iso == nil &&
        aperture == nil &&
        focalLength == nil &&
        dateString == nil {
      return nil
    }
  }
}
