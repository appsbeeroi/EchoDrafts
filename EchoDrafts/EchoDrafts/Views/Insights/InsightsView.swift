import SwiftUI
import Charts

struct InsightsView: View {
    
    @State private var viewModel = InsightsViewModel()
    
    var body: some View {
        ZStack {
            backgroundLayer
            
            VStack(spacing: 0) {
                headerSection
                
                if !viewModel.hasEnoughData {
                    emptyStateSection
                } else {
                    contentSection
                }
            }
        }
    }
    
    private var backgroundLayer: some View {
        Image("bg_insights_1")
            .resizable()
            .ignoresSafeArea()
            .overlay {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
            }
    }
    
    private var headerSection: some View {
        HStack {
            Text("Insights")
                .font(.custom("Avenir-Heavy", size: 28))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Spacer()
            
            periodPicker
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 12)
    }
    
    private var periodPicker: some View {
        Menu {
            ForEach(InsightsPeriod.allCases, id: \.self) { period in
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
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 14))
                
                Text(viewModel.selectedPeriod.rawValue)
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
    
    private var contentSection: some View {
        ScrollView {
            VStack(spacing: 20) {
                weeklyComparisonCard
                overviewStatsSection
                weeklyChartCard
                outcomesCard
                topEmotionsCard
                topTriggersCard
                topRecipientsCard
                
                Spacer()
                    .frame(height: 120)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .scrollIndicators(.hidden)
    }
    
    private var weeklyComparisonCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    viewModel.weeklyComparison.isHeavierWeek
                    ? Color(hex: "FFA94D").opacity(0.1)
                    : Color(hex: "4ECDC4").opacity(0.1)
                )
            
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    viewModel.weeklyComparison.isHeavierWeek
                    ? Color(hex: "FFA94D").opacity(0.3)
                    : Color(hex: "4ECDC4").opacity(0.3),
                    lineWidth: 1
                )
            
            HStack(spacing: 16) {
                Image(systemName: viewModel.weeklyComparison.isHeavierWeek ? "exclamationmark.triangle.fill" : "checkmark.shield.fill")
                    .font(.system(size: 32))
                    .foregroundColor(
                        viewModel.weeklyComparison.isHeavierWeek
                        ? Color(hex: "FFA94D")
                        : Color(hex: "4ECDC4")
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.weeklyComparison.isHeavierWeek ? "Heavier Week" : "Steady Week")
                        .font(.custom("Avenir-Heavy", size: 16))
                        .foregroundColor(.white)
                    
                    Text(comparisonText)
                        .font(.custom("Avenir-Medium", size: 13))
                        .foregroundColor(.white.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
            }
            .padding(16)
        }
    }
    
    private var comparisonText: String {
        let diff = viewModel.weeklyComparison.countDifference
        if diff > 0 {
            return "\(diff) more drafts than last week"
        } else if diff < 0 {
            return "\(abs(diff)) fewer drafts than last week"
        } else {
            return "Same as last week"
        }
    }
    
    private var overviewStatsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                statCard(title: "Total Drafts", value: "\(viewModel.totalDrafts)", icon: "doc.text.fill", color: Color(hex: "FFD700"))
                statCard(title: "Completed", value: "\(viewModel.completionRate)%", icon: "checkmark.circle.fill", color: Color(hex: "4ECDC4"))
            }
            
            HStack(spacing: 12) {
                statCard(title: "Avg Cooldown", value: String(format: "%.0fh", viewModel.averageCooldownHours), icon: "clock.fill", color: Color(hex: "74C0FC"))
                statCard(title: "Avg Intensity", value: String(format: "%.1f", viewModel.averageIntensity), icon: "flame.fill", color: Color(hex: "FF6B6B"))
            }
            
            HStack(spacing: 12) {
                statCard(title: "Avg Calmness", value: String(format: "%.1f", viewModel.averageCalmness), icon: "heart.fill", color: Color(hex: "4ECDC4"))
                statCard(title: "Decision Time", value: viewModel.medianDecisionTime, icon: "hourglass", color: Color(hex: "B197FC"))
            }
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        ZStack {
            Image("card_stat_panel_1")
                .resizable()
                .opacity(0.3)
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
            
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
            
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                
                Spacer()
                
                Text(value)
                    .font(.custom("Avenir-Heavy", size: 22))
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.custom("Avenir-Medium", size: 11))
                    .foregroundColor(.white.opacity(0.6))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
        .frame(height: 100)
    }
    
    private var weeklyChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text("Weekly Activity")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            Chart(viewModel.dailyData) { point in
                BarMark(
                    x: .value("Day", point.day),
                    y: .value("Count", point.count)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(6)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel()
                        .foregroundStyle(Color.white.opacity(0.6))
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .foregroundStyle(Color.white.opacity(0.6))
                }
            }
            .frame(height: 160)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private var outcomesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FFD700"))
                
                Text("Outcomes")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            HStack(spacing: 0) {
                ForEach(viewModel.outcomeData) { point in
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(point.color.opacity(0.2))
                                .frame(width: 56, height: 56)
                            
                            Text("\(point.count)")
                                .font(.custom("Avenir-Heavy", size: 20))
                                .foregroundColor(point.color)
                        }
                        
                        Text(point.outcome)
                            .font(.custom("Avenir-Medium", size: 12))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            outcomeBar
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private var outcomeBar: some View {
        GeometryReader { geo in
            let total = viewModel.outcomeData.reduce(0) { $0 + $1.count }
            
            HStack(spacing: 2) {
                ForEach(viewModel.outcomeData) { point in
                    let width = total > 0 ? geo.size.width * CGFloat(point.count) / CGFloat(total) : 0
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(point.color)
                        .frame(width: max(width, point.count > 0 ? 4 : 0), height: 12)
                }
            }
        }
        .frame(height: 12)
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
                emptyDataText
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.topEmotions.indices, id: \.self) { index in
                        let item = viewModel.topEmotions[index]
                        emotionRow(item.emotion, count: item.count, percentage: item.percentage, rank: index + 1)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private func emotionRow(_ emotion: EmotionTag, count: Int, percentage: Int, rank: Int) -> some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(Color(hex: "FFD700"))
                .frame(width: 20)
            
            Image(systemName: emotion.iconName)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: emotion.colorHex))
                .frame(width: 24)
            
            Text(emotion.name)
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white)
            
            Spacer()
            
            Text("\(percentage)%")
                .font(.custom("Avenir-Heavy", size: 14))
                .foregroundColor(Color(hex: emotion.colorHex))
        }
    }
    
    private var topTriggersCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "FFA94D"))
                
                Text("Top Triggers")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            if viewModel.topTriggers.isEmpty {
                emptyDataText
            } else {
                FlowLayout(spacing: 10) {
                    ForEach(viewModel.topTriggers.indices, id: \.self) { index in
                        let item = viewModel.topTriggers[index]
                        triggerChip(item.trigger, count: item.count)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private func triggerChip(_ trigger: TriggerTag, count: Int) -> some View {
        HStack(spacing: 6) {
            Text(trigger.name)
                .font(.custom("Avenir-Medium", size: 13))
            
            Text("\(count)")
                .font(.custom("Avenir-Heavy", size: 12))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.15))
                )
        }
        .foregroundColor(.white.opacity(0.8))
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "FFA94D").opacity(0.15))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "FFA94D").opacity(0.3), lineWidth: 1)
                }
        )
    }
    
    private var topRecipientsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "74C0FC"))
                
                Text("Top Recipients")
                    .font(.custom("Avenir-Heavy", size: 16))
                    .foregroundColor(.white)
            }
            
            if viewModel.topRecipients.isEmpty {
                emptyDataText
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.topRecipients.indices, id: \.self) { index in
                        let item = viewModel.topRecipients[index]
                        recipientRow(item.name, count: item.count, rank: index + 1)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A2E").opacity(0.8))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        )
    }
    
    private func recipientRow(_ name: String, count: Int, rank: Int) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: "74C0FC").opacity(0.2))
                    .frame(width: 32, height: 32)
                
                Text("\(rank)")
                    .font(.custom("Avenir-Heavy", size: 14))
                    .foregroundColor(Color(hex: "74C0FC"))
            }
            
            Text(name)
                .font(.custom("Avenir-Medium", size: 14))
                .foregroundColor(.white)
            
            Spacer()
            
            Text("\(count) drafts")
                .font(.custom("Avenir-Medium", size: 13))
                .foregroundColor(.white.opacity(0.5))
        }
    }
    
    private var emptyDataText: some View {
        Text("Not enough data yet")
            .font(.custom("Avenir-Medium", size: 14))
            .foregroundColor(.white.opacity(0.5))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
    }
    
    private var emptyStateSection: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Image("empty_insights_1")
                    .resizable()
                    .frame(width: 180, height: 180)
                    .opacity(0.3)
                
                Image("mascot_echo_2")
                    .resizable()
                    .frame(width: 120, height: 120)
            }
            
            VStack(spacing: 12) {
                Text("Not Enough Data")
                    .font(.custom("Avenir-Heavy", size: 24))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FFD700"), Color(hex: "FFA500")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Complete a few more drafts to see your patterns and insights. Your analytics will become more useful over time.")
                    .font(.custom("Avenir-Medium", size: 15))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 32)
            
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "4ECDC4"))
                
                Text("All analytics are computed locally")
                    .font(.custom("Avenir-Medium", size: 13))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            Spacer()
        }
    }
}

#Preview {
    InsightsView()
}
