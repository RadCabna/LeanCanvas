import SwiftUI

struct SaveIdeaDialog: View {
    @Binding var ideaName: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    @State private var name: String = ""
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }
            
            VStack(spacing: screenHeight * 0.025) {
                Text("Name your idea")
                    .font(.system(size: screenHeight * 0.028, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, screenHeight * 0.03)
                
                TextField("Enter idea name", text: $name)
                    .font(.system(size: screenHeight * 0.022))
                    .foregroundColor(.white)
                    .padding(screenHeight * 0.015)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(screenWidth * 0.02)
                    .padding(.horizontal, screenWidth * 0.05)
                
                Button(action: {
                    if !name.isEmpty {
                        ideaName = name
                        onSave()
                    }
                }) {
                    Text("Save")
                        .font(.system(size: screenHeight * 0.022, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: screenHeight * 0.06)
                        .background(Color.yellow)
                        .cornerRadius(screenWidth * 0.03)
                }
                .padding(.horizontal, screenWidth * 0.05)
                .padding(.bottom, screenHeight * 0.03)
            }
            .frame(width: screenWidth * 0.8)
            .background(
                RoundedRectangle(cornerRadius: screenWidth * 0.04)
                    .fill(Color.black)
            )
            .overlay(
                RoundedRectangle(cornerRadius: screenWidth * 0.04)
                    .stroke(Color("lineColor"), lineWidth: 2)
            )
        }
        .onAppear {
            name = ideaName
        }
    }
}
