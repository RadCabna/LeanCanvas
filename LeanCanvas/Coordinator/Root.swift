import SwiftUI
import UIKit

class OrientationManager: ObservableObject {
    @Published var isHorizontalLock = true
    
    static var shared: OrientationManager = .init()
    
    func lockToPortrait() {
        DispatchQueue.main.async {
            self.isHorizontalLock = true
            self.forceUpdateOrientation()
        }
    }
    
    func unlockAllOrientations() {
        DispatchQueue.main.async {
            self.isHorizontalLock = false
            self.forceUpdateOrientation()
        }
    }
    
    private func forceUpdateOrientation() {
        if #available(iOS 16.0, *) {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
                print("No window scene found")
                return
            }
            let orientations: UIInterfaceOrientationMask = isHorizontalLock ? .portrait : .allButUpsideDown
            windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: orientations)) { error in
                print("Orientation update error: \(error.localizedDescription)")
            }
            
            // Также обновляем все window controllers
            for window in windowScene.windows {
                window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
            }
        } else {
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
}

struct RootView: View {
    @ObservedObject private var nav: NavGuard = NavGuard.shared
    @ObservedObject private var orientationManager: OrientationManager = OrientationManager.shared
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                switch nav.currentScreen {
                case .LOADING:
                    Loading()
                        .ignoresSafeArea()
                case .ONBOARDING:
                    Onboarding()
                        .ignoresSafeArea()
                case .MAIN:
                    Main()
                        .ignoresSafeArea()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear {
            let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "HasCompletedOnboarding")
            
            if hasCompletedOnboarding {
                orientationManager.lockToPortrait()
                nav.currentScreen = .MAIN
            } else {
                orientationManager.unlockAllOrientations()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                    orientationManager.lockToPortrait()
                    
                    withAnimation(.easeInOut(duration: 0.5)) {
                        nav.currentScreen = .ONBOARDING
                    }
                }
            }
        }
    }
}

#Preview {
    RootView()
}
