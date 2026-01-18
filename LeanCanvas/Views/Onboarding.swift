import SwiftUI

struct Onboarding: View {
    @State private var currentPage = 0
    @ObservedObject private var nav: NavGuard = NavGuard.shared
    
    var body: some View {
        ZStack {
            Image("onboard_\(currentPage + 1)")
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                Button(action: {
                    nextPage()
                }) {
                    Image(currentPage == 2 ? "getStartedButton" : "buttonNext")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.7)
                }
                .padding(.bottom, screenHeight * 0.05)
            }
        }
    }
    
    private func nextPage() {
        if currentPage < 2 {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPage += 1
            }
        } else {
            UserDefaults.standard.set(true, forKey: "HasCompletedOnboarding")
            withAnimation(.easeInOut(duration: 0.5)) {
                nav.currentScreen = .MAIN
            }
        }
    }
}

#Preview {
    Onboarding()
}
