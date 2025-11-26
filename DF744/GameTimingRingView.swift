//
//  GameTimingRingView.swift
//  DF744
//

import SwiftUI
import Combine

class TimingRingViewModel: ObservableObject {
    @Published var gameState: GameState = .ready
    @Published var score: Int = 0
    @Published var streak: Int = 0
    @Published var currentRound: Int = 0
    @Published var markerAngle: Double = 0
    @Published var safeZoneStart: Double = 45
    @Published var safeZoneEnd: Double = 135
    @Published var rotationSpeed: Double = 2.0
    @Published var showingSummary: Bool = false
    @Published var newBadges: [Badge] = []
    @Published var showHelp: Bool = false
    @Published var lastHitQuality: HitQuality? = nil
    
    private var timer: Timer?
    
    enum GameState {
        case ready
        case playing
        case hit
        case miss
    }
    
    enum HitQuality {
        case perfect
        case good
        case miss
        
        var points: Int {
            switch self {
            case .perfect: return 30
            case .good: return 15
            case .miss: return 0
            }
        }
        
        var color: Color {
            switch self {
            case .perfect: return Color("accentNeonGreen")
            case .good: return Color("accentMagenta")
            case .miss: return Color.red
            }
        }
    }
    
    func startGame() {
        gameState = .playing
        currentRound = 1
        score = 0
        streak = 0
        rotationSpeed = 2.0
        generateNewSafeZone()
        startRotation()
    }
    
    private func generateNewSafeZone() {
        let zoneSize = max(60.0, 90.0 - Double(currentRound) * 3)
        safeZoneStart = Double.random(in: 0...360)
        safeZoneEnd = safeZoneStart + zoneSize
    }
    
    private func startRotation() {
        markerAngle = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.markerAngle += self.rotationSpeed
                if self.markerAngle >= 360 {
                    self.markerAngle -= 360
                }
            }
        }
    }
    
    func handleTap() {
        guard gameState == .playing else { return }
        
        timer?.invalidate()
        
        let normalizedMarker = markerAngle.truncatingRemainder(dividingBy: 360)
        let normalizedStart = safeZoneStart.truncatingRemainder(dividingBy: 360)
        let normalizedEnd = safeZoneEnd.truncatingRemainder(dividingBy: 360)
        
        let isInZone: Bool
        if normalizedStart < normalizedEnd {
            isInZone = normalizedMarker >= normalizedStart && normalizedMarker <= normalizedEnd
        } else {
            isInZone = normalizedMarker >= normalizedStart || normalizedMarker <= normalizedEnd
        }
        
        if isInZone {
            let zoneSize = safeZoneEnd - safeZoneStart
            let zoneCenter = (safeZoneStart + zoneSize / 2).truncatingRemainder(dividingBy: 360)
            
            var distanceFromCenter = abs(normalizedMarker - zoneCenter)
            if distanceFromCenter > 180 {
                distanceFromCenter = 360 - distanceFromCenter
            }
            
            let normalizedDistance = distanceFromCenter / (zoneSize / 2)
            
            if normalizedDistance < 0.3 {
                lastHitQuality = .perfect
                score += HitQuality.perfect.points
                streak += 1
                rotationSpeed += 0.3
            } else {
                lastHitQuality = .good
                score += HitQuality.good.points
                streak += 1
                rotationSpeed += 0.15
            }
            
            gameState = .hit
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.currentRound += 1
                self.generateNewSafeZone()
                self.gameState = .playing
                self.startRotation()
            }
        } else {
            lastHitQuality = .miss
            gameState = .miss
            endGame()
        }
    }
    
    func endGame() {
        timer?.invalidate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.showingSummary = true
        }
    }
    
    func checkForNewBadges(store: GameProgressStore) -> [Badge] {
        var badges: [Badge] = []
        
        for badge in Badge.allBadges {
            if badge.gameType == .timingRing && badge.isUnlocked(store: store) {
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
        score = 0
        streak = 0
        currentRound = 0
        markerAngle = 0
        rotationSpeed = 2.0
        showingSummary = false
        newBadges = []
        lastHitQuality = nil
        timer?.invalidate()
    }
}

struct GameTimingRingView: View {
    @ObservedObject var progressStore: GameProgressStore
    @StateObject private var viewModel = TimingRingViewModel()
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
                        Text("Best: \(progressStore.timingRingBestScore)")
                            .font(.caption)
                            .foregroundColor(Color("textSecondary"))
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Streak: \(viewModel.streak)")
                            .font(.headline)
                            .foregroundColor(Color("accentMagenta"))
                        if viewModel.currentRound > 0 {
                            Text("Round \(viewModel.currentRound)")
                                .font(.caption)
                                .foregroundColor(Color("textSecondary"))
                        }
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
                            Image(systemName: "circle.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(Color("accentMagenta"))
                            
                            Text("Timing Ring")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(Color("textPrimary"))
                            
                            Text("Tap when the marker is inside the glowing zone for maximum points")
                                .font(.body)
                                .foregroundColor(Color("textSecondary"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        
                        Button(action: {
                            viewModel.startGame()
                        }) {
                            Text("Start Game")
                                .font(.headline)
                                .foregroundColor(Color("primaryBackground"))
                                .frame(width: 200, height: 52)
                                .background(Color("accentMagenta"))
                                .cornerRadius(26)
                        }
                        
                        Spacer()
                    }
                } else {
                    Spacer()
                    
                    TimingRingDisplay(viewModel: viewModel)
                        .frame(width: 280, height: 280)
                        .onTapGesture {
                            viewModel.handleTap()
                        }
                    
                    if let quality = viewModel.lastHitQuality {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(quality.color)
                                .frame(width: 12, height: 12)
                            
                            Text(quality == .perfect ? "Perfect!" : quality == .good ? "Good" : "Miss")
                                .font(.headline)
                                .foregroundColor(quality.color)
                        }
                        .transition(.scale.combined(with: .opacity))
                    } else if viewModel.gameState == .playing {
                        Text("Tap when in the zone")
                            .font(.headline)
                            .foregroundColor(Color("accentNeonGreen"))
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
                progressStore.updateTimingRingScore(viewModel.score, streak: viewModel.streak)
                viewModel.newBadges = viewModel.checkForNewBadges(store: progressStore)
            }
        }
        .sheet(isPresented: $viewModel.showHelp) {
            HelpSheetView(
                title: "How to Play",
                instructions: [
                    "Watch the marker rotate around the ring",
                    "A glowing zone shows the target area",
                    "Tap the screen when the marker is inside the zone",
                    "Perfect hits (center of zone) give more points",
                    "Speed increases with each successful hit"
                ]
            )
        }
    }
}

struct TimingRingDisplay: View {
    @ObservedObject var viewModel: TimingRingViewModel
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("borderSoft"), lineWidth: 20)
            
            Circle()
                .trim(from: viewModel.safeZoneStart / 360, to: viewModel.safeZoneEnd / 360)
                .stroke(
                    Color("accentNeonGreen").opacity(0.4),
                    style: StrokeStyle(lineWidth: 24, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: Color("accentNeonGreen").opacity(0.6), radius: 15)
            
            Circle()
                .fill(Color("accentMagenta"))
                .frame(width: 20, height: 20)
                .offset(y: -130)
                .rotationEffect(.degrees(viewModel.markerAngle))
                .shadow(color: Color("accentMagenta").opacity(0.8), radius: 10)
            
            if viewModel.gameState == .hit {
                Circle()
                    .stroke(Color("accentNeonGreen"), lineWidth: 4)
                    .scaleEffect(1.3)
                    .opacity(0.0)
                    .animation(.easeOut(duration: 0.6), value: viewModel.gameState)
            } else if viewModel.gameState == .miss {
                Circle()
                    .stroke(Color.red, lineWidth: 4)
                    .scaleEffect(1.3)
                    .opacity(0.0)
                    .animation(.easeOut(duration: 0.6), value: viewModel.gameState)
            }
        }
    }
}

