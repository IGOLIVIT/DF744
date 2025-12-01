//
//  Badge.swift
//  DF744
//

import Foundation

struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let gameType: GameType?
    let condition: BadgeCondition
    
    enum GameType: String, Codable {
        case patternGlow
        case timingRing
        case splitPaths
        case global
    }
    
    enum BadgeCondition: Codable, Equatable {
        case patternGlowStreak(Int)
        case timingRingStreak(Int)
        case splitPathsStreak(Int)
        case patternGlowScore(Int)
        case timingRingScore(Int)
        case splitPathsScore(Int)
        case totalRounds(Int)
        case longestStreak(Int)
    }
    
    func isUnlocked(store: GameProgressStore) -> Bool {
        switch condition {
        case .patternGlowStreak(let required):
            return store.patternGlowBestStreak >= required
        case .timingRingStreak(let required):
            return store.timingRingBestStreak >= required
        case .splitPathsStreak(let required):
            return store.splitPathsBestStreak >= required
        case .patternGlowScore(let required):
            return store.patternGlowBestScore >= required
        case .timingRingScore(let required):
            return store.timingRingBestScore >= required
        case .splitPathsScore(let required):
            return store.splitPathsBestScore >= required
        case .totalRounds(let required):
            return store.totalRoundsAllGames >= required
        case .longestStreak(let required):
            return store.longestStreakAllGames >= required
        }
    }
    
    static let allBadges: [Badge] = [
        Badge(
            id: "pattern_glow_streak_3",
            name: "Sharp Focus",
            description: "Achieve a 3-round streak in Pattern Glow",
            gameType: .patternGlow,
            condition: .patternGlowStreak(3)
        ),
        Badge(
            id: "pattern_glow_streak_5",
            name: "Pattern Master",
            description: "Achieve a 5-round streak in Pattern Glow",
            gameType: .patternGlow,
            condition: .patternGlowStreak(5)
        ),
        Badge(
            id: "pattern_glow_score_100",
            name: "Century Club",
            description: "Score 100 points in Pattern Glow",
            gameType: .patternGlow,
            condition: .patternGlowScore(100)
        ),
        Badge(
            id: "timing_ring_streak_3",
            name: "Swift Decision",
            description: "Achieve a 3-round streak in Timing Ring",
            gameType: .timingRing,
            condition: .timingRingStreak(3)
        ),
        Badge(
            id: "timing_ring_streak_5",
            name: "Perfect Timing",
            description: "Achieve a 5-round streak in Timing Ring",
            gameType: .timingRing,
            condition: .timingRingStreak(5)
        ),
        Badge(
            id: "timing_ring_score_150",
            name: "Ring Champion",
            description: "Score 150 points in Timing Ring",
            gameType: .timingRing,
            condition: .timingRingScore(150)
        ),
        Badge(
            id: "split_paths_streak_3",
            name: "Path Finder",
            description: "Achieve a 3-round streak in Split Paths",
            gameType: .splitPaths,
            condition: .splitPathsStreak(3)
        ),
        Badge(
            id: "split_paths_streak_5",
            name: "Route Prophet",
            description: "Achieve a 5-round streak in Split Paths",
            gameType: .splitPaths,
            condition: .splitPathsStreak(5)
        ),
        Badge(
            id: "split_paths_score_120",
            name: "Navigator Elite",
            description: "Score 120 points in Split Paths",
            gameType: .splitPaths,
            condition: .splitPathsScore(120)
        ),
        Badge(
            id: "global_rounds_25",
            name: "Dedicated Player",
            description: "Complete 25 rounds across all games",
            gameType: .global,
            condition: .totalRounds(25)
        ),
        Badge(
            id: "global_rounds_100",
            name: "Arcade Veteran",
            description: "Complete 100 rounds across all games",
            gameType: .global,
            condition: .totalRounds(100)
        ),
        Badge(
            id: "global_streak_7",
            name: "Unstoppable",
            description: "Achieve a 7-round streak in any game",
            gameType: .global,
            condition: .longestStreak(7)
        )
    ]
}


