import SwiftUI

@Observable
final class LaunchScreenViewModel {
    
    var isLoading = true
    
    var mascotScale: CGFloat = 0.5
    var mascotOpacity: Double = 0.0
    
    var titleOpacity: Double = 0.0
    var titleOffset: CGFloat = 20
    
    var subtitleOpacity: Double = 0.0
    
    var loaderOpacity: Double = 0.0
    
    private var waveAnimationProgress: Double = 0.0
    private var dotAnimationProgress: Double = 0.0
    
    private var waveTask: Task<Void, Never>?
    private var dotTask: Task<Void, Never>?
    
    @MainActor
    func startLoading() {
        animateMascotAppearance()
        
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            await MainActor.run { animateTitleAppearance() }
        }
        
        Task {
            try? await Task.sleep(for: .milliseconds(500))
            await MainActor.run { animateSubtitleAppearance() }
        }
        
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            await MainActor.run {
                startWaveAnimation()
                startDotAnimation()
                showLoader()
            }
        }
        
        Task {
            try? await Task.sleep(for: .seconds(3))
            await MainActor.run { finishLoading() }
        }
    }
    
    @MainActor
    private func animateMascotAppearance() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            mascotScale = 1.0
            mascotOpacity = 1.0
        }
    }
    
    @MainActor
    private func animateTitleAppearance() {
        withAnimation(.easeOut(duration: 0.5)) {
            titleOpacity = 1.0
            titleOffset = 0
        }
    }
    
    @MainActor
    private func animateSubtitleAppearance() {
        withAnimation(.easeOut(duration: 0.4)) {
            subtitleOpacity = 1.0
        }
    }
    
    @MainActor
    private func showLoader() {
        withAnimation(.easeIn(duration: 0.3)) {
            loaderOpacity = 1.0
        }
    }
    
    @MainActor
    private func startWaveAnimation() {
        waveTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                await MainActor.run {
                    waveAnimationProgress += 0.05
                    if waveAnimationProgress > 3.0 {
                        waveAnimationProgress = 0
                    }
                }
            }
        }
    }
    
    @MainActor
    private func startDotAnimation() {
        dotTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                await MainActor.run {
                    dotAnimationProgress += 0.1
                    if dotAnimationProgress > 3.0 {
                        dotAnimationProgress = 0
                    }
                }
            }
        }
    }
    
    @MainActor
    private func finishLoading() {
        waveTask?.cancel()
        dotTask?.cancel()
        
        withAnimation(.easeInOut(duration: 0.5)) {
            isLoading = false
        }
    }
    
    func waveSize(for index: Int) -> CGFloat {
        let baseSize: CGFloat = 200
        let addition = CGFloat(index) * 60
        return baseSize + addition
    }
    
    func waveOpacity(for index: Int) -> Double {
        let phase = waveAnimationProgress - Double(index) * 0.3
        let normalizedPhase = phase.truncatingRemainder(dividingBy: 1.5)
        
        if normalizedPhase < 0 {
            return 0.0
        }
        
        let opacity = max(0, 0.6 - normalizedPhase * 0.5)
        return opacity
    }
    
    func waveScale(for index: Int) -> CGFloat {
        let phase = waveAnimationProgress - Double(index) * 0.3
        let normalizedPhase = phase.truncatingRemainder(dividingBy: 1.5)
        
        if normalizedPhase < 0 {
            return 1.0
        }
        
        return 1.0 + CGFloat(normalizedPhase) * 0.3
    }
    
    func dotScale(for index: Int) -> CGFloat {
        let phase = dotAnimationProgress - Double(index) * 0.3
        let normalizedPhase = abs(sin(phase * .pi))
        return 0.6 + CGFloat(normalizedPhase) * 0.6
    }
    
    func dotOpacity(for index: Int) -> Double {
        let phase = dotAnimationProgress - Double(index) * 0.3
        let normalizedPhase = abs(sin(phase * .pi))
        return 0.4 + normalizedPhase * 0.6
    }
}
