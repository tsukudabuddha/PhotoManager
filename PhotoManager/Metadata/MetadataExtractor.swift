//
//  MetadataManager.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 3/15/25.
//
import Foundation
import ImageIO

class MetadataExtractor {
  private let imageURL: URL
  private let imageSource: CGImageSource?
  private let imageProperties: [String: Any]?
  
  init(url: URL) {
    imageURL = url
    imageSource = CGImageSourceCreateWithURL(url as CFURL, nil)
    if let source = imageSource {
      imageProperties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any]
    } else {
      imageProperties = nil
    }
  }
  
  func extractMetadata() throws -> PhotoMetadata {
    let date = try getPhotoDate()
    let exifData = getEXIFData()
    let tiffData = getTIFFData()
    return PhotoMetadata(date: date, exifData: exifData, tiffData: tiffData)
  }
  
  // MARK: EXIF Data
  private func getEXIFData() -> EXIFData? {
    guard let imageProperties = imageProperties else { return nil }
    
    let exifDict = imageProperties[kCGImagePropertyExifDictionary as String] as? [String: Any]
    return EXIFData(from: exifDict)
  }
  
  // MARK: TIFF Data
  private func getTIFFData() -> TIFFData? {
    guard let imageProperties = imageProperties else { return nil }
    
    let tiffDict = imageProperties[kCGImagePropertyTIFFDictionary as String] as? [String: Any]
    return TIFFData(from: tiffDict)
  }
  
  // MARK: Date
  enum PhotoDateError: Error {
    case exifDateParsingFailed(String)
    case fileSystemDateUnavailable(Error?)
    case noDateAvailable
  }
  
  func getPhotoDate() throws -> Date {
    // Try EXIF date first (most accurate for photos)
    if let exifData = getEXIFData(),
       let dateString = exifData.dateString {
      if let exifDate = formatEXIFDateString(dateString) {
        return exifDate
      } else {
        throw PhotoDateError.exifDateParsingFailed(dateString)
      }
    }
    
    // Fall back to file creation date
    do {
      if let creationDate = try imageURL.resourceValues(forKeys: [.creationDateKey]).creationDate {
        return creationDate
      }
      
      // Last resort: modification date
      if let modificationDate = try imageURL.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate {
        return modificationDate
      }
      
      // If we get here, no dates were available
      throw PhotoDateError.noDateAvailable
    } catch {
      throw PhotoDateError.fileSystemDateUnavailable(error)
    }
  }
  
  // Helper to parse EXIF date format
  private func formatEXIFDateString(_ dateString: String) -> Date? {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
    return formatter.date(from: dateString)
  }
}
