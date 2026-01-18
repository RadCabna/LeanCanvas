import SwiftUI

struct ChallengeDialog: View {
    @Binding var isChallenge: Bool
    let onStart: (Bool) -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: screenHeight * 0.03) {
                HStack {
                    Text("Start challenge (10 min)")
                        .font(.system(size: screenHeight * 0.022, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {
                        isChallenge.toggle()
                    }) {
                        Image(isChallenge ? "onToggle" : "offToggle")
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenHeight * 0.04)
                    }
                }
                .padding(.top, screenHeight * 0.03)
                .padding(.horizontal, screenWidth * 0.05)
                
                Button(action: {
                    onStart(isChallenge)
                }) {
                    Image("createButton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.6)
                }
                .padding(.bottom, screenHeight * 0.03)
            }
            .frame(width: screenWidth * 0.85)
            .background(
                RoundedRectangle(cornerRadius: screenWidth * 0.04)
                    .fill(Color.black)
            )
            .overlay(
                RoundedRectangle(cornerRadius: screenWidth * 0.04)
                    .stroke(Color("lineColor"), lineWidth: 2)
            )
        }
    }
}
