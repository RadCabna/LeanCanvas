import SwiftUI

enum MenuTab {
    case canvas
    case library
}

struct Main: View {
    @State private var selectedTab: MenuTab = .canvas
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                if selectedTab == .canvas {
                    CanvasView()
                } else {
                    LibraryView()
                }
            }
            .padding(.bottom, screenHeight * 0.1)
            
            Image("topFrame")
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
                .overlay(
                    HStack(spacing: 0) {
                        Button(action: {
                            selectedTab = .canvas
                        }) {
                            Image(selectedTab == .canvas ? "canvasOn" : "canvasOff")
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight * 0.05)
                        }
                        
                        Spacer()
                            .frame(width: screenHeight*0.16)
                        
                        Button(action: {
                            selectedTab = .library
                        }) {
                            Image(selectedTab == .library ? "libraryOn" : "libraryOff")
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight * 0.05)
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.1)
                    .padding(.bottom, screenHeight * 0.025)
                    , alignment: .bottom
                )
        }
        .ignoresSafeArea()
    }
}

#Preview {
    Main()
}
