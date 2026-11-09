import SwiftUI

/// Top-level navigation:
/// splash → walkthrough → sign in → personalization → main tabs.
///
/// Walkthrough, sign-in and personalization are shown until completed once
/// (stored in `@AppStorage`). Reset them by deleting the app.
struct AppFlowView: View {
    enum Stage { case splash, walkthrough, auth, personalization, main }

    @AppStorage("hasSeenWalkthrough") private var hasSeenWalkthrough = false
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("hasPersonalized") private var hasPersonalized = false
    @State private var stage: Stage = .splash

    var body: some View {
        ZStack {
            switch stage {
            case .splash:
                SplashView { go(to: nextStage(after: .splash)) }
                    .transition(.opacity.combined(with: .scale(scale: 1.05)))
            case .walkthrough:
                WalkthroughView {
                    hasSeenWalkthrough = true
                    go(to: nextStage(after: .walkthrough))
                }
                .transition(.opacity)
            case .auth:
                AuthFlowView {
                    isSignedIn = true
                    go(to: nextStage(after: .auth))
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            case .personalization:
                PersonalizationFlowView {
                    hasPersonalized = true
                    go(to: .main)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            case .main:
                MainTabView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
    }

    /// The next stage that still needs to be shown.
    private func nextStage(after stage: Stage) -> Stage {
        let order: [Stage] = [.splash, .walkthrough, .auth, .personalization, .main]
        let start = (order.firstIndex(of: stage) ?? 0) + 1
        for candidate in order[start...] {
            switch candidate {
            case .walkthrough where !hasSeenWalkthrough: return candidate
            case .auth where !isSignedIn: return candidate
            case .personalization where !hasPersonalized: return candidate
            case .main: return .main
            default: continue
            }
        }
        return .main
    }

    private func go(to next: Stage) {
        withAnimation(.easeInOut(duration: 0.5)) { stage = next }
    }
}
