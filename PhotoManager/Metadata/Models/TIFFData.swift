//
//  TIFFData.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 3/15/25.
//
import ImageIO

struct TIFFData {
  let cameraMake: String?
  let cameraModel: String?
  let lensModel: String?
  
  init?(from dict: [String: Any]?) {
    guard let dict = dict else { return nil }
    
    cameraMake = dict[kCGImagePropertyTIFFMake as String] as? String
    cameraModel = dict[kCGImagePropertyTIFFModel as String] as? String
    
    // Some cameras store lens info in TIFF dict instead of EXIF
    lensModel = dict["LensModel" as String] as? String
    
    if cameraMake == nil && cameraModel == nil && lensModel == nil {
      return nil
    }
  }
}
