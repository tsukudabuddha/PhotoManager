//
//  PhotoMetadata.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 3/15/25.
//
import Foundation

struct PhotoMetadata {
  let date: Date
  let exifData: EXIFData?
  let tiffData: TIFFData?
  
  init(date: Date, exifData: EXIFData?, tiffData: TIFFData?) {
    self.date = date
    self.exifData = exifData
    self.tiffData = tiffData
  }
  
  // Computed
  var shutterSpeed: Double? {
    exifData?.shutterSpeed
  }
  var iso: Int? {
    exifData?.iso
  }
  var aperture: Double? {
    exifData?.aperture
  }
  var focalLength: Double? {
    exifData?.focalLength
  }
  var cameraMake: String? {
    tiffData?.cameraMake
  }
  var cameraModel: String? {
    tiffData?.cameraModel
  }
  var lensModel: String? {
    tiffData?.lensModel
  }
  
  // Display Representations
  var makeAndModelString: String? {
    guard cameraMake != nil || cameraModel != nil else { return nil }
    
    if let make = cameraMake, let model = cameraModel {
      return make + " " + model
    } else {
      return cameraMake ?? cameraModel
    }
  }
  
  var shutterSpeedString: String? {
    guard let speed = shutterSpeed else { return nil }
    
    // Common shutter speeds and their fractional representations
    if speed >= 1.0 {
      // For values >= 1 second, show as integer or decimal seconds
      return String(format: "%.1f s", speed)
    } else {
      // Convert to fraction (1/x)
      let denominator = Int(round(1.0 / speed))
      return "1/\(denominator) s"
    }
  }
  
  var isoString: String? {
    guard let iso = iso else { return nil }
    
    return "ISO \(iso)"
  }
  
  var apertureString: String? {
    guard let aperture = aperture else { return nil }
    
    // Format to one decimal place
    let string = String(format: "f/%.1f", aperture)
    
    // If it ends with ".0", remove the decimal part for clean integers
    if string.hasSuffix(".0") {
      return "f/\(Int(aperture))"
    }
    
    return string
  }
  
  var focalLengthString: String? {
    guard let focalLength = focalLength else { return nil }
    return "\(Int(round(focalLength)))mm"
  }
}
