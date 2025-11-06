//
//  KeyCode.swift
//  PhotoManager
//
//  Created by Claude Code - Refactoring
//

import Foundation

/// macOS keyboard key codes for keyboard shortcuts
enum KeyCode: UInt16 {
  case z = 6          // Z key - Toggle keep JPG
  case x = 7          // X key - Keep both RAW and JPG
  case c = 8          // C key - Toggle keep RAW
  case space = 49     // Space - Next photo
  case leftArrow = 123  // Left Arrow - Previous photo
  case rightArrow = 124 // Right Arrow - Next photo
}
