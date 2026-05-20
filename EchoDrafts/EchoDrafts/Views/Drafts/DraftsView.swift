import SwiftUI

struct DraftsView: View {
    
    @State private var viewModel = DraftsViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                segmentSection
                searchSection
                
                if viewModel.isEmpty {
                    emptyStateSection
                } else {
                    draftsList
                }
            }
        }
        .sheet(isPresented: $viewModel.showDraftDetail) {
            if let draft = viewModel.selectedDraft {
                DraftDetailView(draft: draft)
            }
        }
        .overlay {
            if viewModel.showDeleteConfirmation {
                deleteConfirmationOverlay
            }
        }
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
            Text("Drafts")
                .font(.custom("Avenir-Heavy", size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Spacer()
            
            sortButton
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
    
    private var sortButton: some View {
        Menu {
            ForEach(DraftSortOption.allCases, id: \.self) { option in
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
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 14, weight: .semibold))
                
                Text(viewModel.sortOption.rawValue)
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
    
    private var segmentSection: some View {
        HStack(spacing: 8) {
            ForEach(DraftSegment.allCases, id: \.self) { segment in
                segmentButton(segment)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
    
    private func segmentButton(_ segment: DraftSegment) -> some View {
        let isSelected = viewModel.selectedSegment == segment
        let count: Int
        
        switch segment {
        case .sealed: count = viewModel.sealedCount
        case .ready: count = viewModel.readyCount
        case .opened: count = viewModel.openedCount
        }
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedSegment = segment
            }
            HapticsManager.shared.selection()
        } label: {
            VStack(spacing: 4) {
                Text(segment.rawValue)
                    .font(.custom("Avenir-Heavy", size: 14))
                
                Text("\(count)")
                    .font(.custom("Avenir-Medium", size: 12))
                    .opacity(0.7)
            }
            .foregroundColor(isSelected ? Color(hex: "1A1A2E") : .white.opacity(0.7))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color(hex: "FFD700") : Color.white.opacity(0.1))
            )
            .overlay {
                if !isSelected {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                }
            }
        }
    }
    
    private var searchSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.5))
            
            TextField("", text: $viewModel.searchText, prompt: Text("Search drafts...").foregroundColor(.white.opacity(0.4)))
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
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
    
    private var draftsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredDrafts) { draft in
                    DraftRowCard(
                        draft: draft,
                        emotion: viewModel.emotion(for: draft),
                        segment: viewModel.selectedSegment,
                        onTap: {
                            if draft.isReadyToOpen {
                                viewModel.openDraft(draft)
                            } else {
                                viewModel.selectDraft(draft)
                            }
                        },
                        onArchive: { viewModel.archiveDraft(draft) },
                        onDelete: { viewModel.confirmDelete(draft) }
                    )
                }
                
                Spacer()
                    .frame(height: 120)
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image("mascot_echo_2")
                .resizable()
                .frame(width: 120, height: 120)
                .opacity(0.8)
            
            Text(viewModel.emptyMessage)
                .font(.custom("Avenir-Medium", size: 16))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    private var deleteConfirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showDeleteConfirmation = false
                }
            
            VStack(spacing: 20) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: "FF6B6B"))
                
                Text("Delete Draft?")
                    .font(.custom("Avenir-Heavy", size: 22))
                    .foregroundColor(.white)
                
                Text("This action cannot be undone. Your analytics history for this draft will also be removed.")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack(spacing: 12) {
                    Button {
                        viewModel.showDeleteConfirmation = false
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
                        viewModel.deleteDraft()
                        viewModel.showDeleteConfirmation = false
                    } label: {
                        Text("Delete")
                            .font(.custom("Avenir-Heavy", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(hex: "FF6B6B"))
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
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    DraftsView()
}
