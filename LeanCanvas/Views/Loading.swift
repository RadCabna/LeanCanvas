import SwiftUI

struct Loading: View {
    @State private var progress: CGFloat = 0.0
    @Environment(\.verticalSizeClass) var verticalSizeClass
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if verticalSizeClass == .regular {
                    Image("loadPortrait")
                        .resizable()
                        .ignoresSafeArea()
                } else {
                    Image("loadLandscape")
                        .resizable()
                        .ignoresSafeArea()
                }
                
                VStack {
                    Spacer()
                    
                    Image("loadingBarBack")
                        .resizable()
                        .scaledToFit()
                        .frame(width: min(geometry.size.width, geometry.size.height) * 0.8)
                        .overlay(
                            GeometryReader { barGeometry in
                                ZStack {
                                    HStack(spacing: 0) {
                                        Rectangle()
                                            .fill(Color.yellow)
                                            .frame(width: barGeometry.size.width * progress)
                                        
                                        Spacer(minLength: 0)
                                    }
                                    .mask(
                                        Image("loadingBarBack")
                                            .resizable()
                                            .scaledToFit()
                                    )
                                    
                                    Text("Loading")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.cyan)
                                }
                            }
                        )
                        .padding(.bottom, 60)
                }
            }
        }
        .onAppear {
            startLoading()
        }
    }
    
    private func startLoading() {
        withAnimation(.linear(duration: 5.0)) {
            progress = 1.0
        }
    }
}

#Preview {
    Loading()
}
