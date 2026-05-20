import SwiftUI

struct NewDraftView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = NewDraftViewModel()
    @FocusState private var isBodyFocused: Bool
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 24) {
                        recipientSection
                        bodySection
                        emotionSection
                        intensitySection
                        triggersSection
                        cooldownSection
                        
                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .scrollIndicators(.hidden)
                
                saveButtonSection
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }
    
    private var backgroundLayer: some View {
        Image("bg_drafts_1")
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
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text("New Draft")
                .font(.custom("Avenir-Heavy", size: 18))
                .foregroundColor(.white)
            
            Spacer()
            
            Color.clear
                .frame(width: 36, height: 36)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }
    
    private var recipientSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("To (optional)")
            
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FFD700"))
                    .frame(width: 24)
                
                TextField("", text: $viewModel.recipientName, prompt: Text("Who is this for?").foregroundColor(.white.opacity(0.4)))
                    .font(.custom("Avenir-Medium", size: 16))
                    .foregroundColor(.white)
            }
            .padding(16)
            .background(inputBackground)
        }
    }
    
    private var bodySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionLabel("Your Message")
                
                Spacer()
                
                Text("\(viewModel.bodyCharacterCount)/5000")
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(viewModel.bodyCharacterCount > 5000 ? Color(hex: "FF6B6B") : .white.opacity(0.4))
            }
            
            ZStack(alignment: .topLeading) {
                if viewModel.body.isEmpty {
                    Text("Write what you're feeling right now...")
                        .font(.custom("Avenir-Medium", size: 16))
                        .foregroundColor(.white.opacity(0.4))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                }
                
                TextEditor(text: $viewModel.body)
                    .font(.custom("Avenir-Medium", size: 16))
                    .foregroundColor(.white)
                    .focused($isBodyFocused)
                    .scrollContentBackground(.hidden)
                    .padding(12)
            }
            .frame(minHeight: 150)
            .background(inputBackground)
        }
    }
    
    private var emotionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("How do you feel?")
            
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(viewModel.emotions) { emotion in
                        emotionChip(emotion)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
        }
    }
    
    private func emotionChip(_ emotion: EmotionTag) -> some View {
        let isSelected = viewModel.selectedEmotionId == emotion.id
        
        return Button {
            viewModel.selectEmotion(emotion.id)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: emotion.iconName)
                    .font(.system(size: 16))
                
                Text(emotion.name)
                    .font(.custom("Avenir-Medium", size: 14))
            }
            .foregroundColor(isSelected ? Color(hex: "1A1A2E") : Color(hex: emotion.colorHex))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color(hex: emotion.colorHex) : Color(hex: emotion.colorHex).opacity(0.15))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(hex: emotion.colorHex).opacity(0.5), lineWidth: 1)
            }
        }
    }
    
    private var intensitySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionLabel("Intensity")
                
                Spacer()
                
                Text("\(viewModel.emotionIntensity)/5")
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { level in
                    intensityButton(level)
                }
            }
        }
    }
    
    private func intensityButton(_ level: Int) -> some View {
        let isSelected = viewModel.emotionIntensity >= level
        let color = viewModel.selectedEmotion.map { Color(hex: $0.colorHex) } ?? Color(hex: "FFD700")
        
        return Button {
            viewModel.emotionIntensity = level
            HapticsManager.shared.selection()
        } label: {
            ZStack {
                Circle()
                    .fill(isSelected ? color : color.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Circle()
                    .stroke(color.opacity(0.5), lineWidth: 1)
                    .frame(width: 44, height: 44)
                
                Text("\(level)")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(isSelected ? Color(hex: "1A1A2E") : color)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    private var triggersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Triggers (optional)")
            
            FlowLayout(spacing: 10) {
                ForEach(viewModel.triggers) { trigger in
                    triggerChip(trigger)
                }
            }
        }
    }
    
    private func triggerChip(_ trigger: TriggerTag) -> some View {
        let isSelected = viewModel.selectedTriggerIds.contains(trigger.id)
        
        return Button {
            viewModel.toggleTrigger(trigger.id)
        } label: {
            Text(trigger.name)
                .font(.custom("Avenir-Medium", size: 13))
                .foregroundColor(isSelected ? Color(hex: "1A1A2E") : .white.opacity(0.8))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color(hex: "FFD700") : Color.white.opacity(0.1))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                }
        }
    }
    
    private var cooldownSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionLabel("Cooldown Period")
                
                Spacer()
                
                Image(systemName: "clock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text(viewModel.cooldownDisplayText)
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(Color(hex: "FFD700"))
            }
            
            HStack(spacing: 8) {
                ForEach(viewModel.cooldownPresets, id: \.self) { hours in
                    cooldownButton(hours)
                }
            }
        }
    }
    
    private func cooldownButton(_ hours: Int) -> some View {
        let isSelected = viewModel.cooldownHours == hours && !viewModel.customCooldown
        
        return Button {
            viewModel.selectCooldown(hours)
        } label: {
            Text(viewModel.cooldownLabel(hours: hours))
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(isSelected ? Color(hex: "1A1A2E") : .white.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color(hex: "FFD700") : Color.white.opacity(0.1))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color.clear : Color.white.opacity(0.2), lineWidth: 1)
                }
        }
    }
    
    private var saveButtonSection: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.white.opacity(0.1))
            
            Button {
                if viewModel.saveDraft() {
                    dismiss()
                }
            } label: {
                ZStack {
                    Image("button_primary_gold_1")
                        .resizable()
                        .frame(width: 280, height: 56)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18, weight: .semibold))
                        
                        Text("Seal Draft")
                            .font(.custom("Avenir-Heavy", size: 18))
                    }
                    .foregroundColor(Color(hex: "1A1A2E"))
                }
                .opacity(viewModel.canSave ? 1 : 0.5)
            }
            .disabled(!viewModel.canSave)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
            .background(Color(hex: "0D1B2A").opacity(0.95))
        }
    }
    
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.custom("Avenir-Heavy", size: 14))
            .foregroundColor(.white.opacity(0.7))
    }
    
    private var inputBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.white.opacity(0.08))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
            totalHeight = currentY + lineHeight
        }
        
        return (CGSize(width: maxWidth, height: totalHeight), positions)
    }
}

#Preview {
    NewDraftView()
}
