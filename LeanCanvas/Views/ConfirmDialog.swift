import SwiftUI

struct ConfirmDialog: View {
    let title: String
    let message: String
    let confirmText: String
    let cancelText: String
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: screenHeight * 0.025) {
                Text(title)
                    .font(.system(size: screenHeight * 0.028, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, screenHeight * 0.03)
                    .padding(.horizontal, screenWidth * 0.05)
                
                Text(message)
                    .font(.system(size: screenHeight * 0.02))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, screenWidth * 0.05)
                
                HStack(spacing: screenWidth * 0.03) {
                    Button(action: onCancel) {
                        Text(cancelText)
                            .font(.system(size: screenHeight * 0.02, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: screenHeight * 0.06)
                            .background(Color.gray.opacity(0.3))
                            .cornerRadius(screenWidth * 0.03)
                    }
                    
                    Button(action: onConfirm) {
                        Text(confirmText)
                            .font(.system(size: screenHeight * 0.02, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: screenHeight * 0.06)
                            .background(Color.yellow)
                            .cornerRadius(screenWidth * 0.03)
                    }
                }
                .padding(.horizontal, screenWidth * 0.05)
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
