import SwiftUI

struct EmotionPulseCard: View {
    
    let data: [(emotion: EmotionTag, count: Int)]
    let averageIntensity: Double
    
    var body: some View {
        ZStack {
            cardBackground
            cardContent
        }
    }
    
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: "1A1A2E"),
                        Color(hex: "1A1A2E").opacity(0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "FFD700").opacity(0.3),
                                Color.white.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
    }
    
    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerRow
            
            if data.isEmpty {
                emptyState
            } else {
                emotionBars
                intensityRow
            }
        }
        .padding(16)
    }
    
    private var headerRow: some View {
        HStack {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "FFD700"))
            
            Text("Emotional Pulse")
                .font(.custom("Avenir-Heavy", size: 16))
                .foregroundColor(.white)
            
            Spacer()
            
            Text("7 days")
                .font(.custom("Avenir-Medium", size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
    }
    
    private var emptyState: some View {
        Text("Write your first draft to see patterns")
            .font(.custom("Avenir-Medium", size: 14))
            .foregroundColor(.white.opacity(0.5))
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 20)
    }
    
    private var emotionBars: some View {
        VStack(spacing: 10) {
            ForEach(data, id: \.emotion.id) { item in
                emotionRow(item.emotion, count: item.count)
            }
        }
    }
    
    private func emotionRow(_ emotion: EmotionTag, count: Int) -> some View {
        let maxCount = data.map { $0.count }.max() ?? 1
        let width = CGFloat(count) / CGFloat(maxCount)
        
        return HStack(spacing: 12) {
            Image(systemName: emotion.iconName)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: emotion.colorHex))
                .frame(width: 20)
            
            Text(emotion.name)
                .font(.custom("Avenir-Medium", size: 13))
                .foregroundColor(.white.opacity(0.8))
                .frame(width: 80, alignment: .leading)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: emotion.colorHex))
                        .frame(width: geo.size.width * width, height: 8)
                }
            }
            .frame(height: 8)
            
            Text("\(count)")
                .font(.custom("Avenir-Heavy", size: 13))
                .foregroundColor(.white)
                .frame(width: 24, alignment: .trailing)
        }
    }
    
    private var intensityRow: some View {
        HStack {
            Text("Avg intensity")
                .font(.custom("Avenir-Medium", size: 12))
                .foregroundColor(.white.opacity(0.5))
            
            Spacer()
            
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { level in
                    Circle()
                        .fill(
                            Double(level) <= averageIntensity
                            ? Color(hex: "FFD700")
                            : Color.white.opacity(0.2)
                        )
                        .frame(width: 8, height: 8)
                }
                
                Text(String(format: "%.1f", averageIntensity))
                    .font(.custom("Avenir-Heavy", size: 12))
                    .foregroundColor(Color(hex: "FFD700"))
                    .padding(.leading, 4)
            }
        }
        .padding(.top, 8)
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        EmotionPulseCard(
            data: [
                (EmotionTag.defaultEmotions[0], 5),
                (EmotionTag.defaultEmotions[1], 3),
                (EmotionTag.defaultEmotions[2], 2)
            ],
            averageIntensity: 3.5
        )
        .padding()
    }
}
