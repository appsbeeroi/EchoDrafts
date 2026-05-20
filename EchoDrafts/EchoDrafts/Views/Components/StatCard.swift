import SwiftUI

struct StatCard: View {
    
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        ZStack {
            cardBackground
            cardContent
        }
        .frame(height: 100)
    }
    
    private var cardBackground: some View {
        ZStack {
            Image("card_stat_panel_1")
                .resizable()
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "1A1A2E").opacity(0.7))
            
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
        }
    }
    
    private var cardContent: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            Spacer()
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(.custom("Avenir-Heavy", size: 28))
                        .foregroundColor(.white)
                    
                    Text(title)
                        .font(.custom("Avenir-Medium", size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
        }
        .padding(14)
    }
}

#Preview {
    ZStack {
        Color(hex: "0D1B2A")
            .ignoresSafeArea()
        
        HStack(spacing: 12) {
            StatCard(
                title: "Sealed",
                value: "3",
                icon: "lock.fill",
                color: Color(hex: "FFD700")
            )
            
            StatCard(
                title: "Cooled",
                value: "5",
                icon: "snow",
                color: Color(hex: "74C0FC")
            )
        }
        .padding()
    }
}
