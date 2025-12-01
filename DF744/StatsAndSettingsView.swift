//
//  StatsAndSettingsView.swift
//  DF744
//

import SwiftUI

struct StatsAndSettingsView: View {
    @ObservedObject var progressStore: GameProgressStore
    @Environment(\.dismiss) var dismiss
    @State private var showResetAlert = false
    
    var unlockedBadges: [Badge] {
        Badge.allBadges.filter { $0.isUnlocked(store: progressStore) }
    }
    
    var lockedBadges: [Badge] {
        Badge.allBadges.filter { !$0.isUnlocked(store: progressStore) }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    OverallStatsSection(progressStore: progressStore)
                    
                    PerGameStatsSection(progressStore: progressStore)
                    
                    BadgesSection(unlockedBadges: unlockedBadges, lockedBadges: lockedBadges)
                    
                    SettingsSection(showResetAlert: $showResetAlert)
                    
                    Spacer()
                        .frame(height: 20)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
            .background(Color("primaryBackground").ignoresSafeArea())
            .navigationTitle("Stats & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color("accentNeonGreen"))
                }
            }
            .alert("Reset All Progress", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    progressStore.resetAllProgress()
                    dismiss()
                }
            } message: {
                Text("This will permanently delete all your progress, statistics, badges, and reset the onboarding. Are you sure?")
            }
        }
    }
}

struct OverallStatsSection: View {
    @ObservedObject var progressStore: GameProgressStore
    
    var approximateMinutesPlayed: Int {
        progressStore.totalRoundsAllGames * 2
    }
    
    var unlockedBadgesCount: Int {
        Badge.allBadges.filter { $0.isUnlocked(store: progressStore) }.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overall Statistics")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Color("textPrimary"))
            
            VStack(spacing: 12) {
                StatRow(
                    icon: "clock.fill",
                    title: "Approximate Time Played",
                    value: "\(approximateMinutesPlayed) min",
                    color: Color("accentNeonGreen")
                )
                
                StatRow(
                    icon: "gamecontroller.fill",
                    title: "Total Rounds Played",
                    value: "\(progressStore.totalRoundsAllGames)",
                    color: Color("accentMagenta")
                )
                
                StatRow(
                    icon: "star.fill",
                    title: "Badges Unlocked",
                    value: "\(unlockedBadgesCount) / \(Badge.allBadges.count)",
                    color: Color("accentNeonGreen")
                )
                
                StatRow(
                    icon: "flame.fill",
                    title: "Longest Streak",
                    value: "\(progressStore.longestStreakAllGames)",
                    color: Color("accentMagenta")
                )
            }
            .padding(20)
            .background(Color("cardBackground"))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color("borderSoft"), lineWidth: 1)
            )
        }
    }
}

struct StatRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32)
            
            Text(title)
                .font(.body)
                .foregroundColor(Color("textSecondary"))
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .foregroundColor(Color("textPrimary"))
        }
    }
}

struct PerGameStatsSection: View {
    @ObservedObject var progressStore: GameProgressStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Per-Game Statistics")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Color("textPrimary"))
            
            GameStatsCard(
                gameName: "Pattern Glow",
                icon: "square.grid.3x3.fill",
                color: Color("accentNeonGreen"),
                bestScore: progressStore.patternGlowBestScore,
                bestStreak: progressStore.patternGlowBestStreak,
                roundsPlayed: progressStore.patternGlowTotalRounds
            )
            
            GameStatsCard(
                gameName: "Timing Ring",
                icon: "circle.circle.fill",
                color: Color("accentMagenta"),
                bestScore: progressStore.timingRingBestScore,
                bestStreak: progressStore.timingRingBestStreak,
                roundsPlayed: progressStore.timingRingTotalRounds
            )
            
            GameStatsCard(
                gameName: "Split Paths",
                icon: "arrow.triangle.branch",
                color: Color("accentNeonGreen"),
                bestScore: progressStore.splitPathsBestScore,
                bestStreak: progressStore.splitPathsBestStreak,
                roundsPlayed: progressStore.splitPathsTotalRounds
            )
        }
    }
}

struct GameStatsCard: View {
    let gameName: String
    let icon: String
    let color: Color
    let bestScore: Int
    let bestStreak: Int
    let roundsPlayed: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("secondaryBackground"))
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)
                }
                .frame(width: 48, height: 48)
                
                Text(gameName)
                    .font(.headline)
                    .foregroundColor(Color("textPrimary"))
                
                Spacer()
            }
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best Score")
                        .font(.caption)
                        .foregroundColor(Color("textSecondary"))
                    Text("\(bestScore)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best Streak")
                        .font(.caption)
                        .foregroundColor(Color("textSecondary"))
                    Text("\(bestStreak)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("accentMagenta"))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Rounds")
                        .font(.caption)
                        .foregroundColor(Color("textSecondary"))
                    Text("\(roundsPlayed)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("textPrimary"))
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color("cardBackground"))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color("borderSoft"), lineWidth: 1)
        )
    }
}

struct BadgesSection: View {
    let unlockedBadges: [Badge]
    let lockedBadges: [Badge]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Badges")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Color("textPrimary"))
            
            if !unlockedBadges.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Unlocked (\(unlockedBadges.count))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color("accentNeonGreen"))
                    
                    VStack(spacing: 8) {
                        ForEach(unlockedBadges) { badge in
                            BadgeRow(badge: badge, isUnlocked: true)
                        }
                    }
                }
            }
            
            if !lockedBadges.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Locked (\(lockedBadges.count))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color("textSecondary"))
                    
                    VStack(spacing: 8) {
                        ForEach(lockedBadges) { badge in
                            BadgeRow(badge: badge, isUnlocked: false)
                        }
                    }
                }
            }
        }
    }
}

struct BadgeRow: View {
    let badge: Badge
    let isUnlocked: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color("accentNeonGreen").opacity(0.2) : Color("borderSoft").opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(systemName: isUnlocked ? "star.fill" : "lock.fill")
                    .font(.title3)
                    .foregroundColor(isUnlocked ? Color("accentNeonGreen") : Color("textSecondary"))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(badge.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isUnlocked ? Color("textPrimary") : Color("textSecondary"))
                
                Text(badge.description)
                    .font(.caption)
                    .foregroundColor(Color("textSecondary"))
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color("cardBackground"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isUnlocked ? Color("accentNeonGreen").opacity(0.3) : Color("borderSoft"), lineWidth: 1)
        )
    }
}

struct SettingsSection: View {
    @Binding var showResetAlert: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Color("textPrimary"))
            
            Button(action: {
                showResetAlert = true
            }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.title3)
                        .foregroundColor(.red)
                    
                    Text("Reset all progress")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.red.opacity(0.6))
                }
                .padding(16)
                .background(Color("cardBackground"))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
}


