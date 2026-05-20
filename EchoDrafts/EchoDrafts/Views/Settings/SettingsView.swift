import SwiftUI

struct SettingsView: View {
    
    @State private var viewModel = SettingsViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                ScrollView {
                    VStack(spacing: 20) {
                        composeSection
                        dataSection
                        linksSection
                        
                        Spacer()
                            .frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .scrollIndicators(.hidden)
            }
        }
        .sheet(isPresented: $viewModel.showPrivacyPolicy) {
            WebViewSheet(title: "Privacy Policy", url: "https://google.com")
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            ShareSheet(items: ["Check out Echo Drafts - a private space for messages you shouldn't send right away!"])
        }
        .sheet(isPresented: $viewModel.showExportSheet) {
            ShareSheet(items: [viewModel.exportData])
        }
        .overlay {
            if viewModel.showClearDataAlert {
                clearDataOverlay
            }
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_settings_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        HStack {
            Text("Settings")
                .font(.custom("Avenir-Heavy", size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
    
    private var composeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Compose", icon: "pencil.circle.fill")
            
            VStack(spacing: 0) {
                cooldownRow
                divider
                toggleRow(title: "Quick Templates", subtitle: "Enable template suggestions", isOn: $viewModel.quickTemplatesEnabled)
                divider
                toggleRow(title: "Haptic Feedback", subtitle: "Vibrations on actions", isOn: $viewModel.hapticsEnabled)
                divider
                toggleRow(title: "Require Reflection", subtitle: "Must write reflection on decision", isOn: $viewModel.requireReflection)
            }
            .background(cardBackground)
        }
    }
    
    private var cooldownRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Default Cooldown")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white)
                
                Text("Initial waiting period")
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            Menu {
                ForEach(viewModel.cooldownOptions, id: \.self) { hours in
                    Button {
                        viewModel.defaultCooldownHours = hours
                    } label: {
                        HStack {
                            Text(cooldownLabel(hours))
                            if viewModel.defaultCooldownHours == hours {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(cooldownLabel(viewModel.defaultCooldownHours))
                        .font(.custom("Avenir-Heavy", size: 14))
                    
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10))
                }
                .foregroundColor(Color(hex: "FFD700"))
            }
        }
        .padding(16)
    }
    
    private func cooldownLabel(_ hours: Int) -> String {
        if hours >= 24 {
            return "\(hours / 24) day\(hours >= 48 ? "s" : "")"
        }
        return "\(hours) hour\(hours > 1 ? "s" : "")"
    }
    
    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            Toggle("", isOn: isOn)
                .tint(Color(hex: "FFD700"))
                .labelsHidden()
        }
        .padding(16)
    }
    
    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Data", icon: "externaldrive.fill")
            
            VStack(spacing: 0) {
                dataStatsRow
                divider
                actionRow(title: "Export Data", subtitle: "Save your drafts as JSON", icon: "square.and.arrow.up", color: Color(hex: "4ECDC4")) {
                    viewModel.showExportSheet = true
                    HapticsManager.shared.impact(.medium)
                }
                divider
                actionRow(title: "Clear All Data", subtitle: "Delete everything permanently", icon: "trash", color: Color(hex: "FF6B6B")) {
                    viewModel.showClearDataAlert = true
                    HapticsManager.shared.impact(.medium)
                }
            }
            .background(cardBackground)
        }
    }
    
    private var dataStatsRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Storage")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white)
                
                Text("\(viewModel.totalDrafts) drafts, \(viewModel.totalRecipients) recipients")
                    .font(.custom("Avenir-Medium", size: 12))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            Image(systemName: "iphone")
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "74C0FC"))
        }
        .padding(16)
    }
    
    private var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("About", icon: "info.circle.fill")
            
            VStack(spacing: 0) {
                linkRow(title: "Privacy Policy", icon: "lock.shield") {
                    viewModel.showPrivacyPolicy = true
                    HapticsManager.shared.selection()
                }
                divider
                linkRow(title: "Share App", icon: "square.and.arrow.up") {
                    viewModel.shareApp()
                }
            }
            .background(cardBackground)
            
            disclaimerText
        }
    }
    
    private func linkRow(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color(hex: "FFD700"))
                    .frame(width: 28)
                
                Text(title)
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(16)
        }
    }
    
    private func actionRow(title: String, subtitle: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 28)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.custom("Avenir-Medium", size: 15))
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
            .padding(16)
        }
    }
    
    private var disclaimerText: some View {
        VStack(spacing: 8) {
            Image("decor_echo_spark_1")
                .resizable()
                .frame(width: 32, height: 32)
                .opacity(0.5)
            
            Text("Echo Drafts does not send messages and does not provide mental health advice. All data stays on your device.")
                .font(.custom("Avenir-Medium", size: 12))
                .foregroundColor(.white.opacity(0.4))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
    }
    
    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "FFD700"))
            
            Text(title)
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(.white.opacity(0.7))
        }
    }
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(hex: "1A1A2E").opacity(0.8))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            }
    }
    
    private var divider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.08))
            .frame(height: 1)
            .padding(.leading, 60)
    }
    
    private var clearDataOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showClearDataAlert = false
                }
            
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(Color(hex: "FF6B6B"))
                
                Text("Clear All Data?")
                    .font(.custom("Avenir-Heavy", size: 22))
                    .foregroundColor(.white)
                
                Text("This will permanently delete all your drafts, recipients, and settings. This action cannot be undone.")
                    .font(.custom("Avenir-Medium", size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack(spacing: 12) {
                    Button {
                        viewModel.showClearDataAlert = false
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
                        viewModel.clearAllData()
                        viewModel.showClearDataAlert = false
                    } label: {
                        Text("Delete All")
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
    SettingsView()
}
