import SwiftUI

struct TimeUpDialog: View {
    let onSave: () -> Void
    let onContinue: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: screenHeight * 0.03) {
                Text("Time is up!")
                    .font(.system(size: screenHeight * 0.032, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, screenHeight * 0.03)
                
                Text("Save this idea?")
                    .font(.system(size: screenHeight * 0.022))
                    .foregroundColor(.white.opacity(0.8))
                
                VStack(spacing: screenHeight * 0.015) {
                    Button(action: onSave) {
                        Image("yesButton")
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.6)
                    }
                    
                    Button(action: onContinue) {
                        Image("continueTimer")
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.6)
                    }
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
