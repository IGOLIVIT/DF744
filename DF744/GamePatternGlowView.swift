//
//  GamePatternGlowView.swift
//  DF744
//

import SwiftUI
import Combine

class PatternGlowViewModel: ObservableObject {
    @Published var gameState: GameState = .ready
    @Published var currentPattern: [Int] = []
    @Published var playerTaps: [Int] = []
    @Published var score: Int = 0
    @Published var currentRound: Int = 1
    @Published var streak: Int = 0
    @Published var glowingTile: Int? = nil
    @Published var showingSummary: Bool = false
    @Published var newBadges: [Badge] = []
    @Published var showHelp: Bool = false
    
    let gridSize = 9
    let initialSequenceLength = 3
    
    enum GameState {
        case ready
        case showing
        case playing
        case correct
        case wrong
    }
    
    func startRound() {
        gameState = .showing
        playerTaps = []
        
        let sequenceLength = initialSequenceLength + (currentRound - 1)
        currentPattern = (0..<sequenceLength).map { _ in Int.random(in: 0..<gridSize) }
        
        showPattern()
    }
    
    private func showPattern() {
        var delay: Double = 0.5
        
        for (index, tile) in currentPattern.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    self.glowingTile = tile
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        self.glowingTile = nil
                    }
                    
                    if index == self.currentPattern.count - 1 {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            self.gameState = .playing
                        }
                    }
                }
            }
            delay += 0.8
        }
    }
    
    func tileTapped(_ index: Int) {
        guard gameState == .playing else { return }
        
        playerTaps.append(index)
        
        if playerTaps.count <= currentPattern.count {
            let currentIndex = playerTaps.count - 1
            if playerTaps[currentIndex] != currentPattern[currentIndex] {
                gameState = .wrong
                endGame()
                return
            }
            
            if playerTaps.count == currentPattern.count {
                gameState = .correct
                score += currentPattern.count * 10
                streak += 1
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    self.currentRound += 1
                    self.startRound()
                }
            }
        }
    }
    
    func endGame() {
        showingSummary = true
    }
    
    func checkForNewBadges(store: GameProgressStore) -> [Badge] {
        var badges: [Badge] = []
        
        for badge in Badge.allBadges {
            if badge.gameType == .patternGlow && badge.isUnlocked(store: store) {
                if !store.unlockedBadgeIds.contains(badge.id) {
                    badges.append(badge)
                    store.unlockBadge(badge.id)
                }
            }
        }
        
        return badges
    }
    
    func resetGame() {
        gameState = .ready
        currentPattern = []
        playerTaps = []
        score = 0
        currentRound = 1
        streak = 0
        glowingTile = nil
        showingSummary = false
        newBadges = []
    }
}

struct GamePatternGlowView: View {
    @ObservedObject var progressStore: GameProgressStore
    @StateObject private var viewModel = PatternGlowViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color("primaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    if viewModel.gameState != .ready {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(Color("textSecondary"))
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Score: \(viewModel.score)")
                            .font(.headline)
                            .foregroundColor(Color("textPrimary"))
                        Text("Best: \(progressStore.patternGlowBestScore)")
                            .font(.caption)
                            .foregroundColor(Color("textSecondary"))
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Streak: \(viewModel.streak)")
                            .font(.headline)
                            .foregroundColor(Color("accentMagenta"))
                        Text("Round \(viewModel.currentRound)")
                            .font(.caption)
                            .foregroundColor(Color("textSecondary"))
                    }
                    
                    Button(action: {
                        viewModel.showHelp = true
                    }) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color("accentNeonGreen"))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                if viewModel.gameState == .ready {
                    VStack(spacing: 32) {
                        Spacer()
                        
                        VStack(spacing: 16) {
                            Image(systemName: "square.grid.3x3.fill")
                                .font(.system(size: 64))
                                .foregroundColor(Color("accentNeonGreen"))
                            
                            Text("Pattern Glow")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(Color("textPrimary"))
                            
                            Text("Watch tiles light up, then tap them in the same order")
                                .font(.body)
                                .foregroundColor(Color("textSecondary"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        
                        Button(action: {
                            viewModel.startRound()
                        }) {
                            Text("Start Game")
                                .font(.headline)
                                .foregroundColor(Color("primaryBackground"))
                                .frame(width: 200, height: 52)
                                .background(Color("accentNeonGreen"))
                                .cornerRadius(26)
                        }
                        
                        Spacer()
                    }
                } else {
                    Spacer()
                    
                    PatternGridView(viewModel: viewModel)
                        .padding(.horizontal, 24)
                    
                    if viewModel.gameState == .showing {
                        Text("Watch carefully...")
                            .font(.headline)
                            .foregroundColor(Color("accentNeonGreen"))
                    } else if viewModel.gameState == .playing {
                        Text("Tap the tiles in order")
                            .font(.headline)
                            .foregroundColor(Color("accentMagenta"))
                    }
                    
                    Spacer()
                }
            }
            
            if viewModel.showingSummary {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                
                GameSummaryView(
                    score: viewModel.score,
                    streak: viewModel.streak,
                    newBadges: viewModel.newBadges,
                    onPlayAgain: {
                        viewModel.resetGame()
                    },
                    onGoHome: {
                        dismiss()
                    }
                )
                .padding(.horizontal, 32)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.gameState != .ready)
        .onChange(of: viewModel.showingSummary) { newValue in
            if newValue {
                progressStore.updatePatternGlowScore(viewModel.score, streak: viewModel.streak)
                viewModel.newBadges = viewModel.checkForNewBadges(store: progressStore)
            }
        }
        .sheet(isPresented: $viewModel.showHelp) {
            HelpSheetView(
                title: "How to Play",
                instructions: [
                    "Watch as tiles light up in sequence",
                    "After the pattern finishes, tap the tiles in the same order",
                    "Each round adds one more tile to the sequence",
                    "One wrong tap ends the game"
                ]
            )
        }
    }
}

struct PatternGridView: View {
    @ObservedObject var viewModel: PatternGlowViewModel
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<viewModel.gridSize, id: \.self) { index in
                PatternTileView(
                    index: index,
                    isGlowing: viewModel.glowingTile == index,
                    isTapped: viewModel.playerTaps.contains(index),
                    onTap: {
                        viewModel.tileTapped(index)
                    }
                )
            }
        }
    }
}

struct PatternTileView: View {
    let index: Int
    let isGlowing: Bool
    let isTapped: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            RoundedRectangle(cornerRadius: 16)
                .fill(isGlowing ? Color("accentNeonGreen") : Color("cardBackground"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isGlowing ? Color("accentNeonGreen") : Color("borderSoft"),
                            lineWidth: isGlowing ? 3 : 1
                        )
                )
                .shadow(
                    color: isGlowing ? Color("accentNeonGreen").opacity(0.8) : .clear,
                    radius: isGlowing ? 20 : 0
                )
                .scaleEffect(isGlowing ? 1.05 : 1.0)
                .aspectRatio(1.0, contentMode: .fit)
        }
        .animation(.easeInOut(duration: 0.3), value: isGlowing)
    }
}

struct GameSummaryView: View {
    let score: Int
    let streak: Int
    let newBadges: [Badge]
    let onPlayAgain: () -> Void
    let onGoHome: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Text("Round Complete!")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color("textPrimary"))
                
                Text("Final Score: \(score)")
                    .font(.title2)
                    .foregroundColor(Color("accentNeonGreen"))
                
                Text("Streak: \(streak)")
                    .font(.headline)
                    .foregroundColor(Color("accentMagenta"))
            }
            
            if !newBadges.isEmpty {
                VStack(spacing: 12) {
                    Text("New Badges Unlocked!")
                        .font(.headline)
                        .foregroundColor(Color("accentNeonGreen"))
                    
                    ForEach(newBadges) { badge in
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(Color("accentNeonGreen"))
                            Text(badge.name)
                                .font(.subheadline)
                                .foregroundColor(Color("textPrimary"))
                        }
                    }
                }
                .padding()
                .background(Color("cardBackground"))
                .cornerRadius(16)
            }
            
            VStack(spacing: 12) {
                Button(action: onPlayAgain) {
                    Text("Play Again")
                        .font(.headline)
                        .foregroundColor(Color("primaryBackground"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color("accentNeonGreen"))
                        .cornerRadius(26)
                }
                
                Button(action: onGoHome) {
                    Text("Back to Home")
                        .font(.headline)
                        .foregroundColor(Color("textPrimary"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color("cardBackground"))
                        .cornerRadius(26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 26)
                                .stroke(Color("borderSoft"), lineWidth: 1)
                        )
                }
            }
        }
        .padding(32)
        .background(Color("secondaryBackground"))
        .cornerRadius(28)
    }
}

struct HelpSheetView: View {
    @Environment(\.dismiss) var dismiss
    let title: String
    let instructions: [String]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(Array(instructions.enumerated()), id: \.offset) { index, instruction in
                        HStack(alignment: .top, spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color("accentNeonGreen").opacity(0.2))
                                    .frame(width: 32, height: 32)
                                Text("\(index + 1)")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color("accentNeonGreen"))
                            }
                            
                            Text(instruction)
                                .font(.body)
                                .foregroundColor(Color("textPrimary"))
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Spacer()
                        }
                    }
                }
                .padding(24)
            }
            .background(Color("primaryBackground").ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color("accentNeonGreen"))
                }
            }
        }
    }
}

