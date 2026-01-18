import SwiftUI

struct StatusPicker: View {
    @Binding var selectedStatus: IdeaStatus
    @Binding var isExpanded: Bool
    
    let allStatuses: [IdeaStatus] = [.draft, .checking, .postponed]
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: screenWidth * 0.02) {
                    Text("\(selectedStatus.icon) \(selectedStatus.rawValue)")
                        .font(.system(size: screenHeight * 0.018, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: screenHeight * 0.015, weight: .semibold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(.horizontal, screenWidth * 0.04)
                .padding(.vertical, screenHeight * 0.01)
            }
            
            if isExpanded {
                Divider()
                    .background(Color("lineColor"))
                
                ForEach(allStatuses.filter { $0 != selectedStatus }, id: \.self) { status in
                    Button(action: {
                        selectedStatus = status
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isExpanded = false
                        }
                    }) {
                        HStack(spacing: screenWidth * 0.02) {
                            Text("\(status.icon) \(status.rawValue)")
                                .font(.system(size: screenHeight * 0.018, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, screenWidth * 0.04)
                        .padding(.vertical, screenHeight * 0.01)
                    }
                    
                    if status != allStatuses.filter({ $0 != selectedStatus }).last {
                        Divider()
                            .background(Color("lineColor"))
                    }
                }
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .background(
            RoundedRectangle(cornerRadius: screenWidth * 0.02)
                .fill(Color(red: 0.15, green: 0.15, blue: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: screenWidth * 0.02)
                        .stroke(Color("lineColor"), lineWidth: 1)
                )
        )
    }
}
