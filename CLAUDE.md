# BtnProto - Codebase Overview

## Project Summary

**BtnProto** is an iOS puzzle logic game built with SpriteKit where players must press all buttons on a grid. The game features three button types with unique behaviors:

- **Standard buttons** (cyan neon) - toggle adjacent buttons when pressed
- **Locked buttons** (deep purple) - cannot be pressed directly, only toggled by neighbors  
- **Independent buttons** (golden yellow) - only toggle by any other button, but can toggle other buttons themselves

## Architecture & Key Components

### Main Components
- **GameScene.swift**: Main game scene managing gameplay, grid, background, and restart
- **Grid.swift**: Manages button grid layout and coordinates button interactions
- **Level.swift**: Defines level data structures and tracks completion state
- **Button Classes** (in BtnProto/UI/):
  - **StdBtn**: Standard button
  - **LockedBtn**
  - **IndependentBtn**
  - **EmptyBtn**: Placeholder for empty grid positions
- **BehaviorFactory.swift**: Implements button behavior patterns
- **AudioPlayer.swift**: Handles background music and sound effects
- **VibroManager.swift**: Manages haptic feedback

### Architecture Patterns
- **MVC Pattern**: Clear separation between Models, Views, and Controllers
- **Factory Pattern**: BtnFactory, BehaviorFactory, BackgroundFactory
- **Delegate Pattern**: GridDelegate, BtnDelegate, BehaviorDelegate
- **Protocol-Oriented**: Btn protocol defines button interface

### Level Data Format
Uses float values where:
- Integer part = button type (0=empty, 1=standard, 2=locked, 3=independent)
- Decimal part = pressed state (0.1 means pressed)
Example: `3.1` = Independent button, pressed

## Current Development State
- Single level implemented (level1 in GameData.swift)
- Core gameplay loop complete
- Basic UI implemented (main menu exists, levels view empty)

### Visual Effects
- Smooth color transitions
- Gentle scale animations
- Subtle border opacity changes
- Clean geometric icons
- Consistent corner radius
- drop shadows

## Dependencies
- SpriteKit (2D game engine)
- GameplayKit
- AVFoundation (audio)
- UIKit
- No external CocoaPods currently in use

## Build Commands
```bash
xcodebuild -workspace BtnProto.xcworkspace -scheme BtnProto -configuration Debug -sdk iphonesimulator build
```
