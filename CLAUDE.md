# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

玄镜 (Xuanjing) - A SwiftUI iOS app combining Zodiac, MBTI, and Tarot card self-exploration. 100% offline, dark theme with gold accents.

## Build Commands

```bash
cd /Users/jerry/IOS_App/Xuanjing

# Generate Xcode project (after modifying project.yml)
xcodegen generate

# Build
xcodebuild -project Xuanjing.xcodeproj -scheme Xuanjing -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run on specific simulator
xcodebuild -project Xuanjing.xcodeproj -scheme Xuanjing -configuration Debug -destination 'platform=iOS Simulator,id=<DEVICE_ID>' build
```

## Architecture

### State Management
- `AppState` (XuanjingApp.swift): Central ObservableObject managing userProfile, todayReading, showOnboarding
- Accessed via `@EnvironmentObject var appState: AppState` in SwiftUI views

### Persistence
- `UserDefaultsManager`: User profile, onboarding completion, daily reading cache
- No CoreData - all data stored in UserDefaults (profile + JSON-encoded daily reading)

### Daily Seed Algorithm (SeedGenerator.swift)
- Seed = hash(birthday + mbti + "YYYY-MM-DD") ensures same results throughout the day
- Uses LCG (Linear Congruential Generator) with overflow-safe operators (`&*`, `&+`)
- Used for: card selection, energy values, action selection

## Key Data Models

| Model | Location | Purpose |
|-------|----------|---------|
| `UserProfile` | Reading.swift | birthday, mbtiType, zodiac derivation |
| `DailyReading` | Reading.swift | id, date, cards, positions, energy, actions, insights |
| `EnergyValue` | Reading.swift | total, love, career, growth scores (55-95) |
| `TarotCard` | Tarot.swift | 22 Major Arcana with keywords, meanings, actions |
| `Zodiac` | Tarot.swift | 12 signs with dates, elements, symbols |
| `MBTIType` | Tarot.swift | 16 types with traits, strengths, blindspots, cognitiveTendency |

## Theme System

Colors.swift defines `ThemeColors` - dark mode only palette:
- `deepBlack` (#0A0910): Main background
- `nebulaPurple` (#1C1530): Card backgrounds
- `palaceGold` (#D4A843): Accent, CTA buttons

Theme.swift defines `Theme` constants: Fonts, Spacing, CornerRadius, Button, Card dimensions

## Feature Structure

- **Onboarding**: Welcome → Birthday → MBTI → Confirm flow
- **Today**: Energy meter, card preview, action preview, quick access
- **ReadingFlow**: Intention (breathing animation) → CardDraw (7-select-3) → CardReveal (3D flip) → Insight
- **History**: Swift Charts 7-day trend + reading list
- **Encyclopedia**: Three tabs - Zodiac, MBTI, Tarot with rich detail views

## Important Implementation Notes

- All arithmetic in SeedGenerator uses `&*` and `&+` to prevent overflow crashes
- SF Symbols used instead of custom icons (e.g., "square.stack.fill" not "cards.fill")
- JSON encoding/decoding for DailyReading persistence with Codable
- `InsightCategory` enum (love/career/growth) drives tab UI in InsightView
- Card positions (past/present/future) stored as `CardPosition` enum in DailyReading