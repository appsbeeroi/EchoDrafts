import SwiftUI

struct DraftDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: DraftDetailViewModel
    
    init(draft: DraftEntry) {
        self._viewModel = State(initialValue: DraftDetailViewModel(draft: draft))
    }
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 20) {
                        if viewModel.isSealed {
                            sealedContent
                        } else {
                            openedContent
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 60)
                }
                .scrollIndicators(.hidden)
                
                if !viewModel.isSealed && viewModel.draft.draftStatus == .opened {
                    decisionSection
                }
            }
        }
        .overlay {
            if viewModel.showDecisionConfirmation {
                decisionConfirmationOverlay
            }
            
            if viewModel.showExtendCooldown {
                extendCooldownOverlay
            }
            
            if viewModel.showBreathingExercise {
                breathingExerciseOverlay
            }
        }
    }
    
    private var backgroundLayer: some View {
        Image(viewModel.isSealed ? "bg_drafts_1" : "bg_today_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(viewModel.isSealed ? "Sealed Draft" : "Draft")
                .font(.custom("Avenir-Heavy", size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
    
    private var sealedContent: some View {
        VStack(spacing: 20) {
            temperatureIndicator
            sealedCard
            actionButtonsSection
            metadataSection
            whyWaitSection
            
            Button {
                dismiss()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Text("I'll Wait")
                        .font(.custom("Avenir-Heavy", size: 16))
                }
                .foregroundColor(Color(hex: "FFD700"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "FFD700").opacity(0.15))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
                        }
                )
            }
        }
    }
    
    private var temperatureIndicator: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Message Temperature")
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Text(viewModel.temperatureLabel)
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(viewModel.temperatureColor)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "FF6B6B"), Color(hex: "FFA94D"), Color(hex: "FFD700"), Color(hex: "4ECDC4"), Color(hex: "74C0FC")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * viewModel.temperatureProgress, height: 12)
                    
                    Circle()
                        .fill(.white)
                        .frame(width: 20, height: 20)
                        .shadow(color: .black.opacity(0.3), radius: 4)
                        .offset(x: geo.size.width * viewModel.temperatureProgress - 10)
                }
            }
            .frame(height: 20)
            
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "FF6B6B"))
                
                Text("Hot")
                    .font(.custom("Avenir-Medium", size: 11))
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("Cold")
                    .font(.custom("Avenir-Medium", size: 11))
                    .foregroundColor(.white.opacity(0.5))
                
                Image(systemName: "snowflake")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "74C0FC"))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private var sealedCard: some View {
        ZStack {
            Image("card_sealed_frame_1")
                .resizable()
                .opacity(0.5)
            
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
            
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
            
            VStack(spacing: 16) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: "FFD700"))
                
                circularProgress
                
                Text(viewModel.timeRemainingText)
                    .font(.custom("Avenir-Heavy", size: 28))
                    .foregroundColor(.white)
                
                Text("until unlock")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(28)
        }
        .frame(height: 260)
    }
    
    private var circularProgress: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 8)
                .frame(width: 90, height: 90)
            
            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 90, height: 90)
                .rotationEffect(.degrees(-90))
        }
    }
    
    private var actionButtonsSection: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.showExtendCooldown = true
                HapticsManager.shared.impact(.medium)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: "FFA94D"))
                    
                    Text("Extend")
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "FFA94D").opacity(0.1))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "FFA94D").opacity(0.3), lineWidth: 1)
                        }
                )
            }
            
            Button {
                viewModel.showBreathingExercise = true
                HapticsManager.shared.impact(.medium)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: "wind")
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: "4ECDC4"))
                    
                    Text("Breathe")
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "4ECDC4").opacity(0.1))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "4ECDC4").opacity(0.3), lineWidth: 1)
                        }
                )
            }
        }
    }
    
    private var metadataSection: some View {
        VStack(spacing: 12) {
            metadataRow(icon: "person.fill", title: "To", value: viewModel.draft.recipientSnapshotName.isEmpty ? "No Recipient" : viewModel.draft.recipientSnapshotName)
            
            if let emotion = viewModel.emotion {
                metadataRow(icon: emotion.iconName, title: "Feeling", value: emotion.name, color: Color(hex: emotion.colorHex))
            }
            
            metadataRow(icon: "flame.fill", title: "Intensity", value: "\(viewModel.draft.emotionIntensity)/5")
            metadataRow(icon: "calendar", title: "Created", value: DateHelper.formatRelativeDate(viewModel.draft.createdAt))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private func metadataRow(icon: String, title: String, value: String, color: Color = .white) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color.opacity(0.7))
                .frame(width: 24)
            
            Text(title)
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.6))
            
            Spacer()
            
            Text(value)
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(color)
        }
    }
    
    private var whyWaitSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image("decor_echo_spark_1")
                    .resizable()
                    .frame(width: 24, height: 24)
                
                Text("Why the wait?")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            
            Text("Emotions are temporary, but words can last forever. This pause gives you space to reflect and respond thoughtfully instead of reactively.")
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "FFD700").opacity(0.08))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(hex: "FFD700").opacity(0.2), lineWidth: 1)
                }
        )
    }
    
    private var extendCooldownOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showExtendCooldown = false
                }
            
            VStack(spacing: 20) {
                Image(systemName: "clock.badge.plus")
                    .font(.system(size: 48))
                    .foregroundColor(Color(hex: "FFA94D"))
                
                Text("Extend Cooldown")
                    .font(.custom("Avenir-Heavy", size: 22))
                    .foregroundColor(.white)
                
                Text("Need more time to cool down? Add extra hours to your waiting period.")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack(spacing: 10) {
                    ForEach([1, 3, 6, 12], id: \.self) { hours in
                        Button {
                            viewModel.extendCooldown(hours: hours)
                        } label: {
                            Text("+\(hours)h")
                                .font(.custom("Avenir-Heavy", size: 15))
                                .foregroundColor(Color(hex: "1A1A2E"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "FFA94D"))
                                )
                        }
                    }
                }
                
                Button {
                    viewModel.showExtendCooldown = false
                } label: {
                    Text("Cancel")
                        .font(.custom("Avenir-Heavy", size: 16))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 8)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(hex: "1A1A2E"))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    }
            )
            .padding(.horizontal, 24)
        }
    }
    
    private var breathingExerciseOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Take a Breath")
                    .font(.custom("Avenir-Heavy", size: 24))
                    .foregroundColor(.white)
                
                ZStack {
                    Circle()
                        .fill(Color(hex: "4ECDC4").opacity(0.1))
                        .frame(width: 200, height: 200)
                    
                    Circle()
                        .fill(Color(hex: "4ECDC4").opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(viewModel.breathingScale)
                    
                    Circle()
                        .stroke(Color(hex: "4ECDC4").opacity(0.5), lineWidth: 3)
                        .frame(width: 200, height: 200)
                        .scaleEffect(viewModel.breathingScale)
                    
                    Text(viewModel.breathingText)
                        .font(.custom("Avenir-Heavy", size: 20))
                        .foregroundColor(Color(hex: "4ECDC4"))
                }
                
                Text("Round \(viewModel.breathingRound)/3")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.5))
                
                Button {
                    viewModel.stopBreathing()
                } label: {
                    Text("Done")
                        .font(.custom("Avenir-Heavy", size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.15))
                        )
                }
            }
        }
        .onAppear {
            viewModel.startBreathing()
        }
    }
    
    private var openedContent: some View {
        VStack(spacing: 20) {
            readOnceBanner
            messageCard
            metadataSection
            
            if let triggers = viewModel.triggers, !triggers.isEmpty {
                triggersSection(triggers)
            }
        }
    }
    
    private var readOnceBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "eye.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "FFD700"))
            
            Text("Read once before editing")
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(Color(hex: "FFD700"))
            
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "FFD700").opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1)
                }
        )
    }
    
    private var messageCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !viewModel.draft.title.isEmpty {
                Text(viewModel.draft.title)
                    .font(.custom("Avenir-Heavy", size: 18))
                    .foregroundColor(.white)
            }
            
            Text(viewModel.draft.body)
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            ZStack {
                Image("card_draft_frame_1")
                    .resizable()
                    .opacity(0.3)
                
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "1A1A2E").opacity(0.8))
                
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            }
        )
    }
    
    private func triggersSection(_ triggers: [TriggerTag]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Triggers")
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(.white.opacity(0.6))
            
            FlowLayout(spacing: 8) {
                ForEach(triggers) { trigger in
                    Text(trigger.name)
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                }
            }
        }
    }
    
    private var decisionSection: some View {
        VStack(spacing: 12) {
            Text("What do you want to do?")
                .font(.custom("Avenir-Heavy", size: 16))
                .foregroundColor(.white)
            
            VStack(spacing: 10) {
                decisionButton(
                    title: "No Longer Needed",
                    subtitle: "This message doesn't matter anymore",
                    icon: "xmark.circle.fill",
                    color: Color(hex: "4ECDC4"),
                    decision: .abandoned
                )
                
                decisionButton(
                    title: "Rewrite Calmer",
                    subtitle: "Create a new, thoughtful version",
                    icon: "pencil.circle.fill",
                    color: Color(hex: "FFD700"),
                    decision: .reworked
                )
                
                decisionButton(
                    title: "Sent Outside",
                    subtitle: "I already sent something similar",
                    icon: "paperplane.circle.fill",
                    color: Color(hex: "FFA94D"),
                    decision: .sentOutside
                )
            }
        }
        .padding(20)
        .background(Color(hex: "0D1B2A").opacity(0.95))
    }
    
    private func decisionButton(title: String, subtitle: String, icon: String, color: Color, decision: DraftStatus) -> some View {
        Button {
            viewModel.prepareDecision(decision)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.custom("Avenir-Heavy", size: 15))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.custom("Avenir-Medium", size: 12))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(color.opacity(0.1))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    }
            )
        }
    }
    
    private var decisionConfirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: viewModel.pendingDecision == .abandoned ? "checkmark.circle.fill" : "pencil.circle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text(viewModel.decisionTitle)
                    .font(.custom("Avenir-Heavy", size: 22))
                    .foregroundColor(.white)
                
                if viewModel.pendingDecision != .reworked {
                    calmnessSlider
                }
                
                reflectionField
                
                HStack(spacing: 12) {
                    Button {
                        viewModel.showDecisionConfirmation = false
                    } label: {
                        Text("Cancel")
                            .font(.custom("Avenir-Heavy", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.15))
                            )
                    }
                    
                    Button {
                        viewModel.confirmDecision()
                        dismiss()
                    } label: {
                        Text("Confirm")
                            .font(.custom("Avenir-Heavy", size: 16))
                            .foregroundColor(Color(hex: "1A1A2E"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(hex: "FFD700"))
                            )
                    }
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(hex: "1A1A2E"))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    }
            )
            .padding(.horizontal, 24)
        }
    }
    
    private var calmnessSlider: some View {
        VStack(spacing: 10) {
            Text("How calm do you feel now?")
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { level in
                    Button {
                        viewModel.calmnessScore = level
                        HapticsManager.shared.selection()
                    } label: {
                        Text("\(level)")
                            .font(.custom("Avenir-Heavy", size: 16))
                            .foregroundColor(level <= viewModel.calmnessScore ? Color(hex: "1A1A2E") : .white)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(level <= viewModel.calmnessScore ? Color(hex: "4ECDC4") : Color.white.opacity(0.1))
                            )
                    }
                }
            }
        }
    }
    
    private var reflectionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Reflection (optional)")
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            TextField("", text: $viewModel.reflectionText, prompt: Text("What did you learn?").foregroundColor(.white.opacity(0.3)), axis: .vertical)
                .font(.custom("Avenir-Medium", size: 15))
                .foregroundColor(.white)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.08))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        }
                )
        }
    }
}

#Preview {
    DraftDetailView(
        draft: DraftEntry(
            recipientSnapshotName: "Manager",
            body: "I cannot believe you assigned this project to someone else...",
            unlockAt: Date().addingTimeInterval(3600),
            emotionIntensity: 4
        )
    )
}
