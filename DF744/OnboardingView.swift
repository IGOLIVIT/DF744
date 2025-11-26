//
//  OnboardingView.swift
//  DF744
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var progressStore: GameProgressStore
    @State private var currentPage = 0
    @State private var animateGradient = false
    @State private var animateShapes = false
    
    var body: some View {
        ZStack {
            Color("primaryBackground")
                .ignoresSafeArea()
            
            AnimatedBackground(animate: animateGradient)
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPageView(
                        title: "Train your quick choices",
                        description: "Experience elegant decision-making in a neon world of patterns and timing",
                        illustrationIndex: 0,
                        animateShapes: animateShapes
                    )
                    .tag(0)
                    
                    OnboardingPageView(
                        title: "Multiple challenges await",
                        description: "Each mini-game focuses on patterns, timing, and split-second choices",
                        illustrationIndex: 1,
                        animateShapes: animateShapes
                    )
                    .tag(1)
                    
                    OnboardingPageView(
                        title: "Track your progress",
                        description: "Unlock badges, build streaks, and watch your skills improve with each session",
                        illustrationIndex: 2,
                        animateShapes: animateShapes
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                VStack(spacing: 24) {
                    PageIndicator(currentPage: currentPage, totalPages: 3)
                    
                    if currentPage < 2 {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                currentPage += 1
                            }
                        }) {
                            Text("Next")
                                .font(.headline)
                                .foregroundColor(Color("primaryBackground"))
                                .frame(maxWidth: 400)
                                .frame(height: 52)
                                .background(Color("accentNeonGreen"))
                                .cornerRadius(26)
                        }
                        .padding(.horizontal, 32)
                    } else {
                        Button(action: {
                            withAnimation {
                                progressStore.completeOnboarding()
                            }
                        }) {
                            Text("Start playing")
                                .font(.headline)
                                .foregroundColor(Color("primaryBackground"))
                                .frame(maxWidth: 400)
                                .frame(height: 52)
                                .background(
                                    LinearGradient(
                                        colors: [Color("accentNeonGreen"), Color("accentMagenta")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(26)
                        }
                        .padding(.horizontal, 32)
                    }
                }
                .padding(.bottom, 40)
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                animateGradient = true
            }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                animateShapes = true
            }
        }
    }
}

struct OnboardingPageView: View {
    let title: String
    let description: String
    let illustrationIndex: Int
    let animateShapes: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 24) {
                    Spacer()
                        .frame(height: max(40, geometry.size.height * 0.08))
                    
                    IllustrationView(index: illustrationIndex, animate: animateShapes)
                        .frame(height: min(280, geometry.size.height * 0.35))
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        Text(title)
                            .font(.system(size: min(34, geometry.size.width * 0.085)))
                            .fontWeight(.bold)
                            .foregroundColor(Color("textPrimary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .lineLimit(3)
                            .minimumScaleFactor(0.7)
                        
                        Text(description)
                            .font(.system(size: min(17, geometry.size.width * 0.045)))
                            .foregroundColor(Color("textSecondary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineLimit(4)
                    }
                    .frame(maxWidth: min(500, geometry.size.width - 40))
                    
                    Spacer()
                        .frame(minHeight: 40)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height)
            }
        }
    }
}

struct IllustrationView: View {
    let index: Int
    let animate: Bool
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            
            ZStack {
                if index == 0 {
                    Circle()
                        .fill(Color("accentNeonGreen").opacity(0.3))
                        .frame(width: size * 0.65, height: size * 0.65)
                        .blur(radius: 40)
                        .offset(x: animate ? 20 : -20, y: animate ? -30 : 30)
                    
                    RoundedRectangle(cornerRadius: 40)
                        .fill(Color("accentMagenta").opacity(0.2))
                        .frame(width: size * 0.5, height: size * 0.5)
                        .blur(radius: 30)
                        .offset(x: animate ? -30 : 20, y: animate ? 20 : -20)
                    
                    Circle()
                        .stroke(Color("accentNeonGreen"), lineWidth: 4)
                        .frame(width: size * 0.43, height: size * 0.43)
                        .scaleEffect(animate ? 1.1 : 0.95)
                } else if index == 1 {
                    let cardSize = min(size * 0.36, 100)
                    let spacing = min(size * 0.4, 110)
                    ForEach(0..<3) { i in
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color("cardBackground"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(i == 1 ? Color("accentNeonGreen") : Color("borderSoft"), lineWidth: 2)
                            )
                            .frame(width: cardSize, height: cardSize)
                            .offset(
                                x: CGFloat(i - 1) * spacing,
                                y: animate && i == 1 ? -10 : 0
                            )
                            .scaleEffect(animate && i == 1 ? 1.05 : 1.0)
                    }
                } else {
                    let badgeSize = min(size * 0.22, 60)
                    VStack(spacing: 20) {
                        HStack(spacing: 12) {
                            BadgeIconView(color: Color("accentNeonGreen"), size: badgeSize)
                            BadgeIconView(color: Color("accentMagenta"), size: badgeSize)
                            BadgeIconView(color: Color("accentNeonGreen"), size: badgeSize)
                        }
                        
                        HStack(spacing: 8) {
                            ForEach(0..<5) { i in
                                Circle()
                                    .fill(i < 3 ? Color("accentNeonGreen") : Color("borderSoft"))
                                    .frame(width: 12, height: 12)
                            }
                        }
                    }
                    .scaleEffect(animate ? 1.05 : 0.98)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: animate)
        }
    }
}

struct BadgeIconView: View {
    let color: Color
    let size: CGFloat
    
    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.2))
            Circle()
                .stroke(color, lineWidth: 2)
            Image(systemName: "star.fill")
                .font(.system(size: size * 0.4))
                .foregroundColor(color)
        }
        .frame(width: size, height: size)
    }
}

struct PageIndicator: View {
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color("accentNeonGreen") : Color("borderSoft"))
                    .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
                    .shadow(color: index == currentPage ? Color("accentNeonGreen").opacity(0.6) : .clear, radius: 8)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: currentPage)
    }
}

struct AnimatedBackground: View {
    let animate: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("accentNeonGreen").opacity(0.15), .clear],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 400
                    )
                )
                .frame(width: 600, height: 600)
                .offset(x: animate ? -100 : -150, y: animate ? -200 : -150)
                .blur(radius: 60)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("accentMagenta").opacity(0.12), .clear],
                        center: .bottomTrailing,
                        startRadius: 0,
                        endRadius: 400
                    )
                )
                .frame(width: 600, height: 600)
                .offset(x: animate ? 150 : 100, y: animate ? 300 : 250)
                .blur(radius: 60)
        }
        .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: animate)
    }
}

