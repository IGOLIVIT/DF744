# Neon Odds Arcade - iOS App

A complete SwiftUI iOS application featuring three mini-games focused on quick decision-making, pattern recognition, and timing skills with a stylish neon design theme.

## 📱 App Structure

### Core Files

1. **DF744App.swift** - Main app entry point (unmodified as per requirements)
2. **ContentView.swift** - Root view that handles onboarding vs home screen display
3. **GameProgressStore.swift** - Data persistence layer using UserDefaults
4. **Badge.swift** - Badge system with 12 unlockable achievements

### Views

#### Onboarding
- **OnboardingView.swift** - 3-page onboarding flow with animations
  - Shows only on first launch
  - Features animated gradient backgrounds
  - Smooth page transitions

#### Main Screens
- **HomeView.swift** - Central hub featuring:
  - Daily Focus card (rotates game suggestions)
  - All games list with stats
  - Progress summary
  - Navigation to Stats & Settings

- **StatsAndSettingsView.swift** - Statistics and settings screen with:
  - Overall statistics
  - Per-game statistics
  - Badge showcase (unlocked/locked)
  - Reset progress functionality

#### Mini-Games

1. **GamePatternGlowView.swift** - Pattern Glow
   - 3x3 grid of tiles
   - Watch tiles light up in sequence
   - Tap tiles in same order
   - Increasing difficulty

2. **GameTimingRingView.swift** - Timing Ring
   - Rotating marker on circular ring
   - Tap when marker is in glowing zone
   - Perfect/good/miss hit detection
   - Speed increases with success

3. **GameSplitPathsView.swift** - Split Paths
   - Horizontal segments
   - Watch preview path
   - Predict final segment
   - More segments as difficulty increases

## 🎨 Color System

Pokerdom-inspired neon palette with 8 custom colors defined in Assets:

- **primaryBackground** - #050810 (Deep dark background)
- **secondaryBackground** - #111827
- **cardBackground** - #151A24 (Card surfaces)
- **accentNeonGreen** - #00F593 (Primary accent)
- **accentMagenta** - #FF1F6A (Secondary accent)
- **textPrimary** - #F9FAFB (Main text)
- **textSecondary** - #9CA3AF (Secondary text)
- **borderSoft** - #1F2933 (Borders/dividers)

## 🎯 Features

### Game Mechanics
- Three fully functional mini-games
- Real-time score tracking
- Streak counting
- Difficulty progression
- Game-specific help screens

### Progression System
- 12 badges to unlock (3 per game + 3 global)
- Streak tracking per game
- Best scores saved
- Round counters
- Longest streak tracking

### UI/UX
- Dark neon theme throughout
- Smooth SwiftUI animations
- Responsive layouts (iPhone & iPad)
- ScrollViews for small screens
- Safe area handling
- No overflowing text or buttons

### Data Persistence
- All progress saved via UserDefaults
- Onboarding completion flag
- Per-game statistics
- Badge unlock states
- Reset functionality with confirmation

## 🎮 Game Details

### Pattern Glow
- **Icon:** square.grid.3x3.fill
- **Color:** Neon Green
- **Skill:** Pattern recognition and visual recall
- **Badges:** Sharp Focus, Pattern Master, Century Club

### Timing Ring
- **Icon:** circle.circle.fill
- **Color:** Magenta
- **Skill:** Timing and precision
- **Badges:** Swift Decision, Perfect Timing, Ring Champion

### Split Paths
- **Icon:** arrow.triangle.branch
- **Color:** Neon Green
- **Skill:** Prediction and tracking
- **Badges:** Path Finder, Route Prophet, Navigator Elite

## 🏆 Badge System

### Per-Game Badges
Each game has 3 badges:
- Streak-based (3 rounds, 5 rounds)
- Score-based (100, 120, 150 points depending on game)

### Global Badges
- Dedicated Player - 25 total rounds
- Arcade Veteran - 100 total rounds
- Unstoppable - 7-round streak in any game

## ⚙️ Technical Details

### Requirements
- iOS 15+
- SwiftUI framework
- No external dependencies
- iPhone target (iPad compatible)

### Architecture
- MVVM pattern with view models for games
- @StateObject / @ObservedObject for state management
- NavigationView for navigation
- UserDefaults for persistence
- Single shared GameProgressStore instance

### Compliance
✅ No "memory" word anywhere
✅ No birds/chickens/feathers
✅ No coins/chips/tokens
✅ No app name on screens
✅ No version numbers displayed
✅ No user accounts/profiles
✅ No location/photos/camera access
✅ All buttons functional
✅ No placeholder content
✅ No TODO comments

## 🚀 Getting Started

1. Open `DF744.xcodeproj` in Xcode
2. Select iPhone target
3. Build and run (⌘+R)
4. Complete onboarding on first launch
5. Play games and unlock badges!

## 📊 Statistics Tracked

- Total rounds played across all games
- Best score per game
- Best streak per game
- Current streak per game
- Longest streak overall
- Badges unlocked count
- Approximate play time (minutes)

## 🎨 Design Philosophy

The app features:
- **Dark neon aesthetic** - Futuristic but not aggressive
- **Generous spacing** - Comfortable card-based layouts
- **Smooth animations** - Subtle glows and transitions
- **Clear typography** - SF Pro with proper hierarchy
- **Consistent visuals** - Unified color scheme and shapes
- **Responsive design** - Works on all iPhone and iPad sizes

## 🔄 Reset Functionality

The Settings screen includes a "Reset all progress" option that:
- Clears all statistics
- Resets all streaks
- Removes badge unlocks
- Resets onboarding flag
- Shows confirmation alert before executing

---

Built with SwiftUI for iOS • Neon design • Three mini-games • Badge system • Full statistics


