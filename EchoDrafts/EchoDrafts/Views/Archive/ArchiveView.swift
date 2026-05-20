import SwiftUI

struct ArchiveView: View {
    
    @State private var viewModel = ArchiveViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                if !viewModel.hasData {
                    emptyStateSection
                } else {
                    contentSection
                }
            }
        }
        .sheet(isPresented: $viewModel.showDraftDetail) {
            if let draft = viewModel.selectedDraft {
                ArchiveDetailView(draft: draft)
            }
        }
        .sheet(isPresented: $viewModel.showPatterns) {
            PatternsSheetView(viewModel: viewModel)
        }
        .overlay {
            if viewModel.showEmotionFilter {
                emotionFilterOverlay
            }
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_archive_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Archive")
                    .font(.custom("Avenir-Heavy", size: 28))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Spacer()
                
                patternsButton
            }
            
            if viewModel.hasData {
                filterRow
                searchSection
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
    
    private var patternsButton: some View {
        Button {
            viewModel.showPatterns = true
            HapticsManager.shared.impact(.medium)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 14))
                
                Text("Patterns")
                    .font(.custom("Avenir-Medium", size: 14))
            }
            .foregroundColor(Color(hex: "FFD700"))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "FFD700").opacity(0.15))
            )
        }
    }
    
    private var filterRow: some View {
        HStack(spacing: 10) {
            periodPicker
            sortPicker
            emotionFilterButton
        }
    }
    
    private var periodPicker: some View {
        Menu {
            ForEach(ArchivePeriod.allCases, id: \.self) { period in
                Button {
                    viewModel.selectedPeriod = period
                    HapticsManager.shared.selection()
                } label: {
                    HStack {
                        Text(period.rawValue)
                        if viewModel.selectedPeriod == period {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "calendar")
                    .font(.system(size: 12))
                
                Text(viewModel.selectedPeriod.rawValue)
                    .font(.custom("Avenir-Medium", size: 12))
            }
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
    
    private var sortPicker: some View {
        Menu {
            ForEach(ArchiveSortOption.allCases, id: \.self) { option in
                Button {
                    viewModel.sortOption = option
                    HapticsManager.shared.selection()
                } label: {
                    HStack {
                        Text(option.rawValue)
                        if viewModel.sortOption == option {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 12))
                
                Text(viewModel.sortOption.rawValue)
                    .font(.custom("Avenir-Medium", size: 12))
            }
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
    
    private var emotionFilterButton: some View {
        Button {
            viewModel.showEmotionFilter = true
            HapticsManager.shared.selection()
        } label: {
            HStack(spacing: 4) {
                if let emotionId = viewModel.selectedEmotionFilter,
                   let emotion = viewModel.storage.emotion(for: emotionId) {
                    Image(systemName: emotion.iconName)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: emotion.colorHex))
                    
                    Text(emotion.name)
                        .font(.custom("Avenir-Medium", size: 12))
                        .foregroundColor(Color(hex: emotion.colorHex))
                } else {
                    Image(systemName: "heart.circle")
                        .font(.system(size: 12))
                    
                    Text("Emotion")
                        .font(.custom("Avenir-Medium", size: 12))
                }
            }
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(viewModel.selectedEmotionFilter != nil ? Color(hex: "FFD700").opacity(0.2) : Color.white.opacity(0.1))
            )
        }
    }
    
    private var searchSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.5))
            
            TextField("", text: $viewModel.searchText, prompt: Text("Search archive...").foregroundColor(.white.opacity(0.4)))
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(.white)
            
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                }
        )
    }
    
    private var contentSection: some View {
        ScrollView {
            VStack(spacing: 16) {
                monthlySummaryCard
                segmentSection
                
                if viewModel.selectedEmotionFilter != nil {
                    activeFilterBadge
                }
                
                if viewModel.isEmpty {
                    noResultsView
                } else {
                    draftsList
                }
                
                Spacer()
                    .frame(height: 120)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .scrollIndicators(.hidden)
    }
    
    private var activeFilterBadge: some View {
        HStack {
            if let emotionId = viewModel.selectedEmotionFilter,
               let emotion = viewModel.storage.emotion(for: emotionId) {
                HStack(spacing: 8) {
                    Image(systemName: emotion.iconName)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: emotion.colorHex))
                    
                    Text("Filtered by: \(emotion.name)")
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Button {
                        viewModel.clearEmotionFilter()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: emotion.colorHex).opacity(0.15))
                )
            }
            
            Spacer()
        }
    }
    
    private var monthlySummaryCard: some View {
        ZStack {
            Image("card_archive_frame_1")
                .resizable()
                .opacity(0.3)
            
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
            
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
            
            VStack(spacing: 16) {
                HStack {
                    Text("Monthly Reflection")
                        .font(.custom("Avenir-Heavy", size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(viewModel.monthlySummary.cooledRate)% cooled")
                        .font(.custom("Avenir-Heavy", size: 14))
                        .foregroundColor(Color(hex: "4ECDC4"))
                }
                
                HStack(spacing: 0) {
                    summaryItem(value: viewModel.monthlySummary.abandoned, label: "Abandoned", color: Color(hex: "4ECDC4"))
                    summaryItem(value: viewModel.monthlySummary.reworked, label: "Reworked", color: Color(hex: "FFD700"))
                    summaryItem(value: viewModel.monthlySummary.sentOutside, label: "Sent", color: Color(hex: "FFA94D"))
                }
            }
            .padding(16)
        }
        .frame(height: 120)
    }
    
    private func summaryItem(value: Int, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text("\(value)")
                .font(.custom("Avenir-Heavy", size: 28))
                .foregroundColor(color)
            
            Text(label)
                .font(.custom("Avenir-Medium", size: 12))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
    
    private var segmentSection: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(ArchiveSegment.allCases, id: \.self) { segment in
                    segmentButton(segment)
                }
            }
            .padding(.horizontal, 4)
        }
        .scrollIndicators(.hidden)
    }
    
    private func segmentButton(_ segment: ArchiveSegment) -> some View {
        let isSelected = viewModel.selectedSegment == segment
        let count = viewModel.countFor(segment)
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedSegment = segment
            }
            HapticsManager.shared.selection()
        } label: {
            HStack(spacing: 6) {
                Text(segment.rawValue)
                    .font(.custom("Avenir-Heavy", size: 14))
                
                Text("\(count)")
                    .font(.custom("Avenir-Medium", size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(isSelected ? Color(hex: "1A1A2E").opacity(0.3) : Color.white.opacity(0.15))
                    )
            }
            .foregroundColor(isSelected ? Color(hex: "1A1A2E") : .white.opacity(0.7))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color(hex: "FFD700") : Color.white.opacity(0.08))
            )
            .overlay {
                if !isSelected {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                }
            }
        }
    }
    
    private var draftsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(viewModel.filteredDrafts) { draft in
                ArchiveRowCard(
                    draft: draft,
                    emotion: viewModel.emotion(for: draft),
                    onTap: { viewModel.selectDraft(draft) },
                    onFavorite: { viewModel.toggleFavorite(draft) }
                )
            }
        }
    }
    
    private var noResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.3))
            
            Text("No results found")
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.top, 60)
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image("mascot_echo_2")
                .resizable()
                .frame(width: 140, height: 140)
            
            VStack(spacing: 12) {
                Text("No History Yet")
                    .font(.custom("Avenir-Heavy", size: 24))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Your completed drafts will appear here. Each decision you make builds your reflection history.")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
    
    private var emotionFilterOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showEmotionFilter = false
                }
            
            VStack(spacing: 20) {
                Text("Filter by Emotion")
                    .font(.custom("Avenir-Heavy", size: 20))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                    ForEach(viewModel.usedEmotions) { emotion in
                        Button {
                            viewModel.selectEmotionFilter(emotion.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: emotion.iconName)
                                    .font(.system(size: 16))
                                
                                Text(emotion.name)
                                    .font(.custom("Avenir-Medium", size: 14))
                            }
                            .foregroundColor(viewModel.selectedEmotionFilter == emotion.id ? Color(hex: "1A1A2E") : Color(hex: emotion.colorHex))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(viewModel.selectedEmotionFilter == emotion.id ? Color(hex: emotion.colorHex) : Color(hex: emotion.colorHex).opacity(0.15))
                            )
                        }
                    }
                }
                
                Button {
                    viewModel.clearEmotionFilter()
                    viewModel.showEmotionFilter = false
                } label: {
                    Text("Clear Filter")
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
}

struct PatternsSheetView: View {
    
    let viewModel: ArchiveViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(hex: "0D1B2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 20) {
                        if let improvement = viewModel.averageCalmnessImprovement {
                            calmnessCard(improvement)
                        }
                        
                        topRecipientsCard
                        topEmotionsCard
                        
                        Spacer()
                            .frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                .scrollIndicators(.hidden)
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            Text("Your Patterns")
                .font(.custom("Avenir-Heavy", size: 24))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Spacer()
            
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
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }
    
    private func calmnessCard(_ improvement: Double) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "4ECDC4").opacity(0.1))
            
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: "4ECDC4").opacity(0.3), lineWidth: 1)
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "arrow.up.heart.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: "4ECDC4"))
                    
                    Spacer()
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Calmness Improvement")
                            .font(.custom("Avenir-Heavy", size: 16))
                            .foregroundColor(.white)
                        
                        Text("Average change from writing to decision")
                            .font(.custom("Avenir-Medium", size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Text(improvement >= 0 ? "+\(String(format: "%.1f", improvement))" : String(format: "%.1f", improvement))
                        .font(.custom("Avenir-Heavy", size: 32))
                        .foregroundColor(improvement >= 0 ? Color(hex: "4ECDC4") : Color(hex: "FF6B6B"))
                }
            }
            .padding(16)
        }
    }
    
    private var topRecipientsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text("Top Recipients")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            if viewModel.topRecipients.isEmpty {
                Text("Not enough data yet")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.5))
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.topRecipients.indices, id: \.self) { index in
                        let item = viewModel.topRecipients[index]
                        HStack {
                            Text("\(index + 1)")
                                .font(.custom("Avenir-Heavy", size: 14))
                                .foregroundColor(Color(hex: "FFD700"))
                                .frame(width: 24)
                            
                            Text(item.name)
                                .font(.custom("Avenir-Medium", size: 15))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("\(item.count) drafts")
                                .font(.custom("Avenir-Medium", size: 13))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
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
    
    private var topEmotionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FF6B6B"))
                
                Text("Top Emotions")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            if viewModel.topEmotions.isEmpty {
                Text("Not enough data yet")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.5))
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.topEmotions.indices, id: \.self) { index in
                        let item = viewModel.topEmotions[index]
                        HStack {
                            Image(systemName: item.emotion.iconName)
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: item.emotion.colorHex))
                                .frame(width: 24)
                            
                            Text(item.emotion.name)
                                .font(.custom("Avenir-Medium", size: 15))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("\(item.count) times")
                                .font(.custom("Avenir-Medium", size: 13))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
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
}

#Preview {
    ArchiveView()
}
