//
//  GameProgressStore.swift
//  DF744
//

import Foundation
import SwiftUI
import Combine

class GameProgressStore: ObservableObject {
    static let shared = GameProgressStore()
    
    @Published var patternGlowBestScore: Int = 0
    @Published var patternGlowBestStreak: Int = 0
    @Published var patternGlowTotalRounds: Int = 0
    @Published var patternGlowCurrentStreak: Int = 0
    
    @Published var timingRingBestScore: Int = 0
    @Published var timingRingBestStreak: Int = 0
    @Published var timingRingTotalRounds: Int = 0
    @Published var timingRingCurrentStreak: Int = 0
    
    @Published var splitPathsBestScore: Int = 0
    @Published var splitPathsBestStreak: Int = 0
    @Published var splitPathsTotalRounds: Int = 0
    @Published var splitPathsCurrentStreak: Int = 0
    
    @Published var totalRoundsAllGames: Int = 0
    @Published var longestStreakAllGames: Int = 0
    @Published var unlockedBadgeIds: Set<String> = []
    @Published var hasCompletedOnboarding: Bool = false
    
    private init() {
        loadProgress()
    }
    
    private func loadProgress() {
        patternGlowBestScore = UserDefaults.standard.integer(forKey: "patternGlowBestScore")
        patternGlowBestStreak = UserDefaults.standard.integer(forKey: "patternGlowBestStreak")
        patternGlowTotalRounds = UserDefaults.standard.integer(forKey: "patternGlowTotalRounds")
        patternGlowCurrentStreak = UserDefaults.standard.integer(forKey: "patternGlowCurrentStreak")
        
        timingRingBestScore = UserDefaults.standard.integer(forKey: "timingRingBestScore")
        timingRingBestStreak = UserDefaults.standard.integer(forKey: "timingRingBestStreak")
        timingRingTotalRounds = UserDefaults.standard.integer(forKey: "timingRingTotalRounds")
        timingRingCurrentStreak = UserDefaults.standard.integer(forKey: "timingRingCurrentStreak")
        
        splitPathsBestScore = UserDefaults.standard.integer(forKey: "splitPathsBestScore")
        splitPathsBestStreak = UserDefaults.standard.integer(forKey: "splitPathsBestStreak")
        splitPathsTotalRounds = UserDefaults.standard.integer(forKey: "splitPathsTotalRounds")
        splitPathsCurrentStreak = UserDefaults.standard.integer(forKey: "splitPathsCurrentStreak")
        
        totalRoundsAllGames = UserDefaults.standard.integer(forKey: "totalRoundsAllGames")
        longestStreakAllGames = UserDefaults.standard.integer(forKey: "longestStreakAllGames")
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        if let badgeIds = UserDefaults.standard.array(forKey: "unlockedBadgeIds") as? [String] {
            unlockedBadgeIds = Set(badgeIds)
        }
    }
    
    func saveProgress() {
        UserDefaults.standard.set(patternGlowBestScore, forKey: "patternGlowBestScore")
        UserDefaults.standard.set(patternGlowBestStreak, forKey: "patternGlowBestStreak")
        UserDefaults.standard.set(patternGlowTotalRounds, forKey: "patternGlowTotalRounds")
        UserDefaults.standard.set(patternGlowCurrentStreak, forKey: "patternGlowCurrentStreak")
        
        UserDefaults.standard.set(timingRingBestScore, forKey: "timingRingBestScore")
        UserDefaults.standard.set(timingRingBestStreak, forKey: "timingRingBestStreak")
        UserDefaults.standard.set(timingRingTotalRounds, forKey: "timingRingTotalRounds")
        UserDefaults.standard.set(timingRingCurrentStreak, forKey: "timingRingCurrentStreak")
        
        UserDefaults.standard.set(splitPathsBestScore, forKey: "splitPathsBestScore")
        UserDefaults.standard.set(splitPathsBestStreak, forKey: "splitPathsBestStreak")
        UserDefaults.standard.set(splitPathsTotalRounds, forKey: "splitPathsTotalRounds")
        UserDefaults.standard.set(splitPathsCurrentStreak, forKey: "splitPathsCurrentStreak")
        
        UserDefaults.standard.set(totalRoundsAllGames, forKey: "totalRoundsAllGames")
        UserDefaults.standard.set(longestStreakAllGames, forKey: "longestStreakAllGames")
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(Array(unlockedBadgeIds), forKey: "unlockedBadgeIds")
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        saveProgress()
    }
    
    func updatePatternGlowScore(_ score: Int, streak: Int) {
        if score > patternGlowBestScore {
            patternGlowBestScore = score
        }
        if streak > patternGlowBestStreak {
            patternGlowBestStreak = streak
        }
        patternGlowCurrentStreak = streak
        patternGlowTotalRounds += 1
        totalRoundsAllGames += 1
        
        if streak > longestStreakAllGames {
            longestStreakAllGames = streak
        }
        saveProgress()
    }
    
    func updateTimingRingScore(_ score: Int, streak: Int) {
        if score > timingRingBestScore {
            timingRingBestScore = score
        }
        if streak > timingRingBestStreak {
            timingRingBestStreak = streak
        }
        timingRingCurrentStreak = streak
        timingRingTotalRounds += 1
        totalRoundsAllGames += 1
        
        if streak > longestStreakAllGames {
            longestStreakAllGames = streak
        }
        saveProgress()
    }
    
    func updateSplitPathsScore(_ score: Int, streak: Int) {
        if score > splitPathsBestScore {
            splitPathsBestScore = score
        }
        if streak > splitPathsBestStreak {
            splitPathsBestStreak = streak
        }
        splitPathsCurrentStreak = streak
        splitPathsTotalRounds += 1
        totalRoundsAllGames += 1
        
        if streak > longestStreakAllGames {
            longestStreakAllGames = streak
        }
        saveProgress()
    }
    
    func unlockBadge(_ badgeId: String) {
        unlockedBadgeIds.insert(badgeId)
        saveProgress()
    }
    
    func resetAllProgress() {
        patternGlowBestScore = 0
        patternGlowBestStreak = 0
        patternGlowTotalRounds = 0
        patternGlowCurrentStreak = 0
        
        timingRingBestScore = 0
        timingRingBestStreak = 0
        timingRingTotalRounds = 0
        timingRingCurrentStreak = 0
        
        splitPathsBestScore = 0
        splitPathsBestStreak = 0
        splitPathsTotalRounds = 0
        splitPathsCurrentStreak = 0
        
        totalRoundsAllGames = 0
        longestStreakAllGames = 0
        unlockedBadgeIds = []
        hasCompletedOnboarding = false
        
        saveProgress()
    }
}

