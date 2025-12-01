//
//  HomeView.swift
//  DF744
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var progressStore: GameProgressStore
    @State private var selectedGame = 0
    @State private var showStats = false
    
    var dailyFocusGame: GameInfo {
        let games = GameInfo.allGames
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return games[dayOfYear % games.count]
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose your challenge")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color("textPrimary"))
                        
                        Text("Train your reaction and decision skills")
                            .font(.subheadline)
                            .foregroundColor(Color("textSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    DailyFocusCard(game: dailyFocusGame, progressStore: progressStore)
                        .padding(.horizontal, 24)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("All Games")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Color("textPrimary"))
                            .padding(.horizontal, 24)
                        
                        ForEach(GameInfo.allGames) { game in
                            GameCard(game: game, progressStore: progressStore)
                                .padding(.horizontal, 24)
                        }
                    }
                    
                    ProgressSummaryCard(progressStore: progressStore)
                        .padding(.horizontal, 24)
                    
                    Spacer()
                        .frame(height: 20)
                }
                .padding(.bottom, 20)
            }
            .background(Color("primaryBackground").ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showStats = true
                    }) {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(Color("accentNeonGreen"))
                    }
                }
            }
            .sheet(isPresented: $showStats) {
                StatsAndSettingsView(progressStore: progressStore)
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct DailyFocusCard: View {
    let game: GameInfo
    @ObservedObject var progressStore: GameProgressStore
    @State private var glowAnimation = false
    
    var currentStreak: Int {
        game.getCurrentStreak(from: progressStore)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Daily Focus")
                    .font(.headline)
                    .foregroundColor(Color("accentNeonGreen"))
                
                Spacer()
                
                Image(systemName: "star.fill")
                    .foregroundColor(Color("accentMagenta"))
                    .scaleEffect(glowAnimation ? 1.2 : 1.0)
            }
            
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("secondaryBackground"))
                    Image(systemName: game.iconName)
                        .font(.system(size: 32))
                        .foregroundColor(Color("accentNeonGreen"))
                }
                .frame(width: 70, height: 70)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.name)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("textPrimary"))
                    
                    Text("Current streak: \(currentStreak) rounds")
                        .font(.subheadline)
                        .foregroundColor(Color("textSecondary"))
                    
                    Text("Target: Reach 7 flawless rounds")
                        .font(.caption)
                        .foregroundColor(Color("accentMagenta"))
                }
                
                Spacer()
            }
            
            NavigationLink(destination: game.destinationView(progressStore: progressStore)) {
                Text("Play now")
                    .font(.headline)
                    .foregroundColor(Color("primaryBackground"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color("accentNeonGreen"))
                    .cornerRadius(24)
            }
        }
        .padding(20)
        .background(Color("cardBackground"))
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color("accentNeonGreen").opacity(0.3), lineWidth: 1)
        )
        .shadow(color: Color("accentNeonGreen").opacity(glowAnimation ? 0.3 : 0.1), radius: 20)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                glowAnimation = true
            }
        }
    }
}

struct GameCard: View {
    let game: GameInfo
    @ObservedObject var progressStore: GameProgressStore
    
    var bestScore: Int {
        game.getBestScore(from: progressStore)
    }
    
    var bestStreak: Int {
        game.getBestStreak(from: progressStore)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color("secondaryBackground"))
                    Image(systemName: game.iconName)
                        .font(.system(size: 28))
                        .foregroundColor(game.accentColor)
                }
                .frame(width: 60, height: 60)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.name)
                        .font(.headline)
                        .foregroundColor(Color("textPrimary"))
                    
                    Text(game.skillDescription)
                        .font(.caption)
                        .foregroundColor(Color("textSecondary"))
                        .lineLimit(2)
                }
                
                Spacer()
            }
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best Score")
                        .font(.caption2)
                        .foregroundColor(Color("textSecondary"))
                    Text("\(bestScore)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(game.accentColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Best Streak")
                        .font(.caption2)
                        .foregroundColor(Color("textSecondary"))
                    Text("\(bestStreak)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("accentMagenta"))
                }
                
                Spacer()
                
                NavigationLink(destination: game.destinationView(progressStore: progressStore)) {
                    Text("Play")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("primaryBackground"))
                        .frame(width: 80, height: 40)
                        .background(game.accentColor)
                        .cornerRadius(20)
                }
            }
        }
        .padding(18)
        .background(Color("cardBackground"))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color("borderSoft"), lineWidth: 1)
        )
    }
}

struct ProgressSummaryCard: View {
    @ObservedObject var progressStore: GameProgressStore
    
    var unlockedBadgesCount: Int {
        Badge.allBadges.filter { $0.isUnlocked(store: progressStore) }.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Progress")
                .font(.headline)
                .foregroundColor(Color("textPrimary"))
            
            HStack(spacing: 20) {
                ProgressStatView(
                    icon: "star.fill",
                    title: "Badges",
                    value: "\(unlockedBadgesCount)/\(Badge.allBadges.count)",
                    color: Color("accentNeonGreen")
                )
                
                ProgressStatView(
                    icon: "flame.fill",
                    title: "Best Streak",
                    value: "\(progressStore.longestStreakAllGames)",
                    color: Color("accentMagenta")
                )
                
                ProgressStatView(
                    icon: "gamecontroller.fill",
                    title: "Total Rounds",
                    value: "\(progressStore.totalRoundsAllGames)",
                    color: Color("accentNeonGreen")
                )
            }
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

struct ProgressStatView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color("textPrimary"))
            
            Text(title)
                .font(.caption2)
                .foregroundColor(Color("textSecondary"))
        }
        .frame(maxWidth: .infinity)
    }
}

struct GameInfo: Identifiable {
    let id: String
    let name: String
    let iconName: String
    let skillDescription: String
    let accentColor: Color
    let gameType: GameType
    
    enum GameType {
        case patternGlow
        case timingRing
        case splitPaths
    }
    
    func destinationView(progressStore: GameProgressStore) -> AnyView {
        switch gameType {
        case .patternGlow:
            return AnyView(GamePatternGlowView(progressStore: progressStore))
        case .timingRing:
            return AnyView(GameTimingRingView(progressStore: progressStore))
        case .splitPaths:
            return AnyView(GameSplitPathsView(progressStore: progressStore))
        }
    }
    
    func getBestScore(from store: GameProgressStore) -> Int {
        switch gameType {
        case .patternGlow:
            return store.patternGlowBestScore
        case .timingRing:
            return store.timingRingBestScore
        case .splitPaths:
            return store.splitPathsBestScore
        }
    }
    
    func getBestStreak(from store: GameProgressStore) -> Int {
        switch gameType {
        case .patternGlow:
            return store.patternGlowBestStreak
        case .timingRing:
            return store.timingRingBestStreak
        case .splitPaths:
            return store.splitPathsBestStreak
        }
    }
    
    func getCurrentStreak(from store: GameProgressStore) -> Int {
        switch gameType {
        case .patternGlow:
            return store.patternGlowCurrentStreak
        case .timingRing:
            return store.timingRingCurrentStreak
        case .splitPaths:
            return store.splitPathsCurrentStreak
        }
    }
    
    static let allGames = [
        GameInfo(
            id: "pattern_glow",
            name: "Pattern Glow",
            iconName: "square.grid.3x3.fill",
            skillDescription: "Train pattern recognition and visual recall",
            accentColor: Color("accentNeonGreen"),
            gameType: .patternGlow
        ),
        GameInfo(
            id: "timing_ring",
            name: "Timing Ring",
            iconName: "circle.circle.fill",
            skillDescription: "Perfect your timing and precision",
            accentColor: Color("accentMagenta"),
            gameType: .timingRing
        ),
        GameInfo(
            id: "split_paths",
            name: "Split Paths",
            iconName: "arrow.triangle.branch",
            skillDescription: "Predict outcomes and track movement",
            accentColor: Color("accentNeonGreen"),
            gameType: .splitPaths
        )
    ]
}


