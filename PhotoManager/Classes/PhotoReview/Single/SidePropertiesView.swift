//
//  SidePropertiesView.swift
//  PhotoManager
//
//  Created by Andrew Tsukuda on 1/8/23.
//

import SwiftUI

struct SidePropertiesView: View {
  let imageData: ReviewImageData
  let index: Int
  let count: Int
  let update: Bool // Hack to update JPG/ RAW text
  
  var body: some View {
    VStack {
      if imageData.hasUsefulMetadata {
        VStack(alignment: .leading) {
          if let makeAndModelString = imageData.metadata.makeAndModelString {
            Text(makeAndModelString)
          }
          if let lensModel = imageData.metadata.lensModel {
            Text(lensModel)
          } else if let focalLength = imageData.metadata.focalLengthString {
            Text(focalLength)
          }
          if let iso = imageData.metadata.isoString {
            Text(iso)
          }
          if let aperture = imageData.metadata.apertureString {
            Text(aperture)
          }
          if let shutterSpeed = imageData.metadata.shutterSpeedString {
            Text(shutterSpeed)
          }
        }.foregroundStyle(.gray)
      }
      Spacer()
      VStack(spacing: 16) {
        HStack(spacing: 2) {
          if imageData.jpgURL != nil {
            Text("JPG")
              .foregroundColor(imageData.keepJPG ? Color.primary : Color.gray)
              .fontWeight(.bold)
          }
          if imageData.rawURL != nil {
            Text("RAW")
              .foregroundColor(imageData.keepRAW ? Color.primary : Color.gray)
              .fontWeight(.bold)
          }
          
        }
        Text(String(describing: index + 1) + "/" + String(describing: count))
      }
    }
  }
}
