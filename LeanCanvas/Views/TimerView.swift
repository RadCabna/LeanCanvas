import SwiftUI

struct TimerView: View {
    @Binding var timeRemaining: Int
    @Binding var isPaused: Bool
    @Binding var isExpanded: Bool
    let onStatusChange: (IdeaStatus) -> Void
    
    var timerColor: Color {
        if isPaused {
            return .orange
        } else if timeRemaining <= 60 {
            return .red
        } else {
            return .yellow
        }
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: screenWidth * 0.03) {
                    Image("timeIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight * 0.025)
                    
                    Text(timeString)
                        .font(.system(size: screenHeight * 0.022, weight: .bold))
                        .foregroundColor(timerColor)
                }
                .padding(.horizontal, screenWidth * 0.04)
                .padding(.vertical, screenHeight * 0.012)
            }
            
            if isExpanded {
                Divider()
                    .background(Color("lineColor"))
                
                Button(action: {
                    isPaused.toggle()
                    onStatusChange(isPaused ? .postponed : .draft)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded = false
                    }
                }) {
                    HStack(spacing: screenWidth * 0.02) {
                        Text(isPaused ? "⏱️ \(timeString)" : "⏸️ Paused")
                            .font(.system(size: screenHeight * 0.018, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, screenWidth * 0.04)
                    .padding(.vertical, screenHeight * 0.01)
                }
                
                Divider()
                    .background(Color("lineColor"))
                
                Button(action: {
                    onStatusChange(.checking)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded = false
                    }
                }) {
                    HStack(spacing: screenWidth * 0.02) {
                        Text("✅ Reviewing")
                            .font(.system(size: screenHeight * 0.018, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, screenWidth * 0.04)
                    .padding(.vertical, screenHeight * 0.01)
                }
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .background(
            RoundedRectangle(cornerRadius: screenWidth * 0.02)
                .fill(Color(red: 0.15, green: 0.15, blue: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: screenWidth * 0.02)
                        .stroke(timerColor, lineWidth: 2)
                )
        )
    }
}
