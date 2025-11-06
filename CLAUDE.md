# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

PhotoManager is a macOS SwiftUI application designed to replace Lightroom for RAW+JPEG photography workflows. It helps organize photo libraries by automatically sorting images by date and handling RAW/JPEG file pairs.

## Building and Running

### Build the project
```bash
xcodebuild -scheme PhotoManager -project PhotoManager.xcodeproj build
```

### Run tests
```bash
# Run all tests
xcodebuild test -scheme PhotoManager -project PhotoManager.xcodeproj

# Run specific test target
xcodebuild test -scheme PhotoManager -project PhotoManager.xcodeproj -only-testing:PhotoManagerTests
xcodebuild test -scheme PhotoManager -project PhotoManager.xcodeproj -only-testing:PhotoManagerUITests
```

### Open in Xcode
```bash
open PhotoManager.xcodeproj
```

## Architecture

### Core Components

**ImageManager** (`PhotoManager/Classes/Shared/ImageManager.swift`)
- Central component for image operations
- Handles importing images from source drives/directories to organized photo library
- Implements file organization by date (YYYY/MMM structure)
- Separates RAW images into dedicated subdirectories
- Provides two main workflows:
  - `saveImages()`: Batch import from removable drives or directories
  - `loadImagesForReview()`: Load images for the review interface
- Groups RAW+JPEG pairs by filename for unified handling

**MetadataExtractor** (`PhotoManager/Metadata/MetadataExtractor.swift`)
- Extracts photo metadata using ImageIO framework
- Retrieves EXIF data (camera settings, lens info, etc.)
- Retrieves TIFF data (make, model, resolution)
- Handles photo date extraction with fallback hierarchy:
  1. EXIF DateTimeOriginal (most accurate)
  2. File creation date
  3. File modification date
- Date information is critical for the automatic organization system

### Application Structure

The app uses a TabView with two main features:

1. **Quick Import** (`PhotoManager/Classes/QuickImport/`)
   - Primary workflow for importing photos from SD cards or directories
   - Automatically detects mounted removable drives
   - Supports selective import by file type (JPEG only, RAW only, Video, or All)
   - Organizes imported files into YYYY/MMM/[Raw] directory structure
   - Uses UserDefaults to persist default destination directory

2. **Review Images** (`PhotoManager/Classes/PhotoReview/`)
   - Browse and review photos from a directory
   - Displays RAW+JPEG pairs together
   - Shows EXIF metadata (camera make/model, settings)
   - Allows saving selected images to destination directory

### File Organization

**Directory Structure:**
```
PhotoLibrary/
├── YYYY/           # Year from photo's EXIF date
│   └── MMM/        # Month abbreviation (Jan, Feb, etc.)
│       ├── Raw/    # RAW files separated here
│       └── *.JPG   # JPEG files at month level
└── Videos/         # Videos separated from photos
    └── YYYY/MMM/
```

**Supported Formats:**
- JPEG: JPG, JPEG, JPE, JIF, JFIF
- RAW: RAF, RAW, GPR, ARW, NEF, DNG
- Video: MP4, MOV

### Key Patterns

**RAW+JPEG Pairing:**
Images are grouped by base filename (excluding extension). For example, `DSC0001.RAF` and `DSC0001.JPG` are treated as a pair in the Review workflow.

**Date-based Organization:**
The `directoryPathComponents(for:)` method in ImageManager generates the YYYY/MMM path structure based on EXIF date, not file system dates. This ensures photos are organized by when they were taken, not when they were copied.

**Background Processing:**
Import operations run on `DispatchQueue.global(qos: .background)` to keep the UI responsive during large imports.

## File Locations

- Main app entry: `PhotoManager/PhotoManagerApp.swift`
- Shared utilities: `PhotoManager/Classes/Utilites/`
- Enums: `PhotoManager/Enums/`
- Models: `PhotoManager/Models/` and `PhotoManager/Metadata/Models/`

## Important Implementation Notes

- The app uses UserDefaults to persist directory selections between sessions
- Progress tracking is implemented for imports but currently reports completion increments, not bytes
- Error handling is minimal in many places (marked with TODO comments)
- The move vs. copy option exists in code but is hardcoded to copy (`move: false`)
- File operations use `FileManager.secureCopyItem()` extension for safe copying that handles existing files
