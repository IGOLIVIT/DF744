//
//  GameSplitPathsView.swift
//  DF744
//

import SwiftUI
import Combine

class SplitPathsViewModel: ObservableObject {
    @Published var gameState: GameState = .ready
    @Published var score: Int = 0
    @Published var streak: Int = 0
    @Published var currentRound: Int = 0
    @Published var numberOfSegments: Int = 4
    @Published var targetSegment: Int = 0
    @Published var currentOrbPosition: CGFloat = 0
    @Published var currentPathIndex: Int = 0
    @Published var selectedSegment: Int? = nil
    @Published var showPreview: Bool = false
    @Published var previewPath: [Int] = []
    @Published var showingSummary: Bool = false
    @Published var newBadges: [Badge] = []
    @Published var showHelp: Bool = false
    @Published var isOrbMoving: Bool = false
    
    enum GameState {
        case ready
        case preview
        case selecting
        case moving
        case correct
        case wrong
    }
    
    func startGame() {
        gameState = .preview
        currentRound = 1
        score = 0
        streak = 0
        numberOfSegments = 4
        startRound()
    }
    
    func startRound() {
        selectedSegment = nil
        currentOrbPosition = 0
        currentPathIndex = 0
        isOrbMoving = false
        
        generatePreviewPath()
        
        gameState = .preview
        showPreview = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            self.showPreview = false
            self.gameState = .selecting
        }
    }
    
    private func generatePreviewPath() {
        previewPath = []
        var current = Int.random(in: 0..<numberOfSegments)
        previewPath.append(current)
        
        let jumps = Int.random(in: 2...4)
        
        for _ in 0..<jumps {
            let jump = [-1, 0, 1].randomElement()!
            current = max(0, min(numberOfSegments - 1, current + jump))
            previewPath.append(current)
        }
        
        targetSegment = previewPath.last ?? 0
    }
    
    func selectSegment(_ segment: Int) {
        guard gameState == .selecting else { return }
        selectedSegment = segment
    }
    
    func confirmSelection() {
        guard selectedSegment != nil, gameState == .selecting else { return }
        
        gameState = .moving
        isOrbMoving = true
        animateOrbMovement()
    }
    
    private func animateOrbMovement() {
        guard !previewPath.isEmpty else { return }
        currentPathIndex = 0
        animateToNextSegment()
    }
    
    private func animateToNextSegment() {
        guard currentPathIndex < previewPath.count else {
            checkResult()
            return
        }
        
        withAnimation(.easeInOut(duration: 0.4)) {
            currentOrbPosition = CGFloat(currentPathIndex)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.currentPathIndex += 1
            self.animateToNextSegment()
        }
    }
    
    private func checkResult() {
        if self.selectedSegment == self.targetSegment {
            self.gameState = .correct
            self.score += 20 + (self.numberOfSegments * 5)
            self.streak += 1
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.currentRound += 1
                if self.currentRound % 3 == 0 && self.numberOfSegments < 6 {
                    self.numberOfSegments += 1
                }
                self.startRound()
            }
        } else {
            self.gameState = .wrong
            self.endGame()
        }
    }
    
    func endGame() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.showingSummary = true
        }
    }
    
    func checkForNewBadges(store: GameProgressStore) -> [Badge] {
        var badges: [Badge] = []
        
        for badge in Badge.allBadges {
            if badge.gameType == .splitPaths && badge.isUnlocked(store: store) {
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
        numberOfSegments = 4
        targetSegment = 0
        currentOrbPosition = 0
        currentPathIndex = 0
        selectedSegment = nil
        showPreview = false
        previewPath = []
        showingSummary = false
        newBadges = []
        isOrbMoving = false
    }
}

struct GameSplitPathsView: View {
    @ObservedObject var progressStore: GameProgressStore
    @StateObject private var viewModel = SplitPathsViewModel()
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
                        Text("Best: \(progressStore.splitPathsBestScore)")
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
                    ScrollView {
                        VStack(spacing: 32) {
                            Spacer()
                                .frame(height: 20)
                            
                            VStack(spacing: 16) {
                                Image(systemName: "arrow.triangle.branch")
                                    .font(.system(size: 64))
                                    .foregroundColor(Color("accentNeonGreen"))
                                
                                Text("Split Paths")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("textPrimary"))
                                
                                Text("Predict where the orb will land")
                                    .font(.body)
                                    .foregroundColor(Color("textSecondary"))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            
                            VStack(alignment: .leading, spacing: 16) {
                                Text("How to play:")
                                    .font(.headline)
                                    .foregroundColor(Color("accentNeonGreen"))
                                
                                InstructionRow(
                                    number: 1,
                                    text: "A green line will show the path preview"
                                )
                                
                                InstructionRow(
                                    number: 2,
                                    text: "Remember which segment the path ends on"
                                )
                                
                                InstructionRow(
                                    number: 3,
                                    text: "Select your prediction and tap Confirm"
                                )
                                
                                InstructionRow(
                                    number: 4,
                                    text: "The orb will move - were you right?"
                                )
                            }
                            .padding(20)
                            .background(Color("cardBackground"))
                            .cornerRadius(20)
                            .padding(.horizontal, 24)
                            
                            Button(action: {
                                viewModel.startGame()
                            }) {
                                Text("Start Game")
                                    .font(.headline)
                                    .foregroundColor(Color("primaryBackground"))
                                    .frame(width: 200, height: 52)
                                    .background(Color("accentNeonGreen"))
                                    .cornerRadius(26)
                            }
                            
                            Spacer()
                                .frame(height: 20)
                        }
                    }
                } else {
                    Spacer()
                    
                    VStack(spacing: 32) {
                        VStack(spacing: 8) {
                            if viewModel.gameState == .preview {
                                Text("Watch the green line!")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("accentNeonGreen"))
                                Text("Remember where it ends (glowing dot)")
                                    .font(.subheadline)
                                    .foregroundColor(Color("textSecondary"))
                            } else if viewModel.gameState == .selecting {
                                Text("Where did the path end?")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("accentMagenta"))
                                Text("Tap a segment, then confirm")
                                    .font(.subheadline)
                                    .foregroundColor(Color("textSecondary"))
                            } else if viewModel.gameState == .moving {
                                Text("Watch the orb move...")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("accentNeonGreen"))
                            } else if viewModel.gameState == .correct {
                                Text("Correct! +\(20 + (viewModel.numberOfSegments * 5))")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("accentNeonGreen"))
                            } else if viewModel.gameState == .wrong {
                                Text("Wrong segment")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.red)
                            }
                        }
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        
                        PathSegmentsView(viewModel: viewModel)
                            .padding(.horizontal, 24)
                        
                        if viewModel.gameState == .selecting, viewModel.selectedSegment != nil {
                            Button(action: {
                                viewModel.confirmSelection()
                            }) {
                                Text("Confirm")
                                    .font(.headline)
                                    .foregroundColor(Color("primaryBackground"))
                                    .frame(width: 160, height: 48)
                                    .background(Color("accentNeonGreen"))
                                    .cornerRadius(24)
                            }
                        }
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
                progressStore.updateSplitPathsScore(viewModel.score, streak: viewModel.streak)
                viewModel.newBadges = viewModel.checkForNewBadges(store: progressStore)
            }
        }
        .sheet(isPresented: $viewModel.showHelp) {
            HelpSheetView(
                title: "How to Play",
                instructions: [
                    "A preview shows the orb's path across segments",
                    "After the preview, select where you think the orb will end",
                    "Tap a segment to select it, then confirm your choice",
                    "Correct predictions earn points",
                    "Difficulty increases with more segments"
                ]
            )
        }
    }
}

struct PathSegmentsView: View {
    @ObservedObject var viewModel: SplitPathsViewModel
    
    var body: some View {
        GeometryReader { geometry in
            let segmentWidth = geometry.size.width / CGFloat(viewModel.numberOfSegments)
            let segmentHeight: CGFloat = 120
            
            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    ForEach(0..<viewModel.numberOfSegments, id: \.self) { index in
                        SegmentView(
                            index: index,
                            isSelected: viewModel.selectedSegment == index,
                            isTarget: viewModel.gameState == .correct || viewModel.gameState == .wrong ? index == viewModel.targetSegment : false,
                            isWrongSelection: viewModel.gameState == .wrong && viewModel.selectedSegment == index && index != viewModel.targetSegment,
                            isPreviewHighlight: viewModel.showPreview && !viewModel.previewPath.isEmpty && index == viewModel.previewPath.last,
                            onTap: {
                                if viewModel.gameState == .selecting {
                                    viewModel.selectSegment(index)
                                }
                            }
                        )
                        .frame(width: segmentWidth, height: segmentHeight)
                    }
                }
                
                if viewModel.showPreview {
                    PreviewPathOverlay(
                        path: viewModel.previewPath,
                        segmentWidth: segmentWidth,
                        segmentHeight: segmentHeight
                    )
                }
                
                if viewModel.isOrbMoving && !viewModel.previewPath.isEmpty {
                    MovingOrbView(
                        viewModel: viewModel,
                        segmentWidth: segmentWidth,
                        segmentHeight: segmentHeight
                    )
                }
            }
        }
        .frame(height: 120)
    }
}

struct SegmentView: View {
    let index: Int
    let isSelected: Bool
    let isTarget: Bool
    let isWrongSelection: Bool
    let isPreviewHighlight: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    isTarget ? Color("accentNeonGreen").opacity(0.3) :
                    isWrongSelection ? Color.red.opacity(0.3) :
                    isPreviewHighlight ? Color("accentNeonGreen").opacity(0.2) :
                    isSelected ? Color("accentMagenta").opacity(0.3) :
                    Color("cardBackground")
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isTarget ? Color("accentNeonGreen") :
                            isWrongSelection ? Color.red :
                            isPreviewHighlight ? Color("accentNeonGreen") :
                            isSelected ? Color("accentMagenta") :
                            Color("borderSoft"),
                            lineWidth: isSelected || isTarget || isWrongSelection || isPreviewHighlight ? 3 : 1
                        )
                )
                .shadow(
                    color: isTarget ? Color("accentNeonGreen").opacity(0.6) :
                           isWrongSelection ? Color.red.opacity(0.6) :
                           isPreviewHighlight ? Color("accentNeonGreen").opacity(0.5) :
                           isSelected ? Color("accentMagenta").opacity(0.4) : .clear,
                    radius: 12
                )
        }
        .padding(4)
    }
}

struct PreviewPathOverlay: View {
    let path: [Int]
    let segmentWidth: CGFloat
    let segmentHeight: CGFloat
    
    @State private var animationProgress: CGFloat = 0
    @State private var showEndPoint: Bool = false
    
    var body: some View {
        ZStack {
            Canvas { context, size in
                guard path.count > 1 else { return }
                
                var pathBuilder = Path()
                let startX = segmentWidth * (CGFloat(path[0]) + 0.5)
                let startY = segmentHeight / 2
                
                pathBuilder.move(to: CGPoint(x: startX, y: startY))
                
                for segment in path.dropFirst() {
                    let x = segmentWidth * (CGFloat(segment) + 0.5)
                    let y = segmentHeight / 2
                    pathBuilder.addLine(to: CGPoint(x: x, y: y))
                }
                
                let trimmedPath = pathBuilder.trimmedPath(from: 0, to: animationProgress)
                
                context.stroke(
                    trimmedPath,
                    with: .color(Color("accentNeonGreen")),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
                )
            }
            
            if !path.isEmpty {
                Circle()
                    .fill(Color("accentNeonGreen"))
                    .frame(width: 10, height: 10)
                    .position(
                        x: segmentWidth * (CGFloat(path[0]) + 0.5),
                        y: segmentHeight / 2
                    )
                
                if showEndPoint && path.count > 1 {
                    Circle()
                        .fill(Color("accentNeonGreen"))
                        .frame(width: 14, height: 14)
                        .shadow(color: Color("accentNeonGreen").opacity(0.8), radius: 8)
                        .position(
                            x: segmentWidth * (CGFloat(path.last!) + 0.5),
                            y: segmentHeight / 2
                        )
                        .scaleEffect(showEndPoint ? 1.2 : 0.8)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8)) {
                animationProgress = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                    showEndPoint = true
                }
            }
        }
    }
}

struct OrbView: View {
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color("accentMagenta"), Color("accentMagenta").opacity(0.6)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 12
                )
            )
            .frame(width: 24, height: 24)
            .shadow(color: Color("accentMagenta").opacity(0.8), radius: 10)
    }
}

struct MovingOrbView: View {
    @ObservedObject var viewModel: SplitPathsViewModel
    let segmentWidth: CGFloat
    let segmentHeight: CGFloat
    
    var body: some View {
        let currentSegmentIndex = min(Int(viewModel.currentOrbPosition), viewModel.previewPath.count - 1)
        let currentSegment = viewModel.previewPath[currentSegmentIndex]
        let progress = viewModel.currentOrbPosition - CGFloat(currentSegmentIndex)
        
        let nextSegment: Int = {
            if currentSegmentIndex < viewModel.previewPath.count - 1 {
                return viewModel.previewPath[currentSegmentIndex + 1]
            } else {
                return currentSegment
            }
        }()
        
        let currentX = segmentWidth * (CGFloat(currentSegment) + 0.5)
        let nextX = segmentWidth * (CGFloat(nextSegment) + 0.5)
        let interpolatedX = currentX + (nextX - currentX) * progress
        
        return OrbView()
            .offset(
                x: interpolatedX - 12,
                y: segmentHeight / 2 - 12
            )
    }
}

struct InstructionRow: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color("accentNeonGreen").opacity(0.2))
                    .frame(width: 28, height: 28)
                Text("\(number)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color("accentNeonGreen"))
            }
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(Color("textPrimary"))
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}

