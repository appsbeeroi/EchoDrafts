import SwiftUI

@Observable
final class OnboardingViewModel {
    
    var currentPage = 0
    var isOnboardingComplete = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "mascot_echo_1",
            title: "Write Before You Send",
            subtitle: "Capture your thoughts in a safe space. No one sees them but you.",
            decorVisible: true
        ),
        OnboardingPage(
            imageName: "card_sealed_frame_1",
            title: "Seal Your Message",
            subtitle: "Lock your draft for hours or days. Give yourself time to cool down.",
            decorVisible: false
        ),
        OnboardingPage(
            imageName: "mascot_echo_2",
            title: "Wait and Reflect",
            subtitle: "Your words stay hidden until the timer ends. No peeking allowed.",
            decorVisible: true
        ),
        OnboardingPage(
            imageName: "card_draft_frame_1",
            title: "Decide With Clarity",
            subtitle: "Read your message later and choose: delete, rewrite, or let it go.",
            decorVisible: false
        )
    ]
    
    var isLastPage: Bool {
        currentPage == pages.count - 1
    }
    
    var progress: CGFloat {
        CGFloat(currentPage + 1) / CGFloat(pages.count)
    }
    
    func nextPage() {
        if isLastPage {
            completeOnboarding()
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPage += 1
            }
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPage -= 1
            }
        }
    }
    
    func skipOnboarding() {
        completeOnboarding()
    }
    
    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        withAnimation(.easeInOut(duration: 0.4)) {
            isOnboardingComplete = true
        }
        NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
    }
}
