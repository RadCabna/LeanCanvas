import SwiftUI

struct LibraryView: View {
    @StateObject private var viewModel = CanvasViewModel.shared
    @State private var openedCardId: UUID?
    @State private var selectedIdea: LeanCanvasIdea?
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()
            
            if viewModel.ideas.isEmpty {
                VStack(spacing: screenHeight * 0.025) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: screenHeight * 0.1))
                        .foregroundColor(.gray)
                    
                    Text("No ideas yet")
                        .font(.system(size: screenHeight * 0.025, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Text("Create your first idea!")
                        .font(.system(size: screenHeight * 0.02))
                        .foregroundColor(.gray.opacity(0.7))
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: screenHeight * 0.015) {
                        ForEach(viewModel.ideas) { idea in
                            LibraryIdeaCard(
                                idea: idea,
                                isOpen: openedCardId == idea.id,
                                onOpen: {
                                    openedCardId = idea.id
                                },
                                onClose: {
                                    if openedCardId == idea.id {
                                        openedCardId = nil
                                    }
                                },
                                onDelete: {
                                    viewModel.deleteIdea(idea)
                                    openedCardId = nil
                                },
                                onTap: {
                                    selectedIdea = idea
                                }
                            )
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.05)
                    .padding(.top, screenHeight * 0.015)
                }
                .padding(.top, screenHeight * 0.12)
            }
            
            Image("topFrame")
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
                .overlay(
                    HStack(alignment: .bottom) {
                        Text("Library")
                            .font(.system(size: screenHeight * 0.022, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Spacer()
                    }
                    .padding(.horizontal, screenWidth * 0.05)
                    .padding(.bottom, screenHeight * 0.015)
                    , alignment: .bottom
                )
        }
        .fullScreenCover(item: $selectedIdea) { idea in
            CanvasEditorView(idea: idea)
        }
    }
}

struct LibraryIdeaCard: View {
    let idea: LeanCanvasIdea
    let isOpen: Bool
    let onOpen: () -> Void
    let onClose: () -> Void
    let onDelete: () -> Void
    let onTap: () -> Void
    
    @StateObject private var viewModel = CanvasViewModel.shared
    @State private var offset: CGFloat = 0
    @State private var isDeleting = false
    @State private var isDragging = false
    
    private let deleteButtonWidth: CGFloat = UIScreen.main.bounds.width * 0.15
    private let openThreshold: CGFloat = -50
    
    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                Spacer()
                
                Button(action: {
                    withAnimation(.easeOut(duration: 0.3)) {
                        isDeleting = true
                        offset = -UIScreen.main.bounds.width
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onDelete()
                    }
                }) {
                    Image("crossButton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.08, height: screenWidth * 0.08)
                }
                .frame(width: deleteButtonWidth)
            }
            
            ZStack {
                Image("libraryRectangle")
                    .resizable()
                    .scaledToFit()
                
                VStack(alignment: .leading, spacing: screenHeight * 0.015) {
                    HStack {
                        Text(idea.name)
                            .font(.system(size: screenHeight * 0.022, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(dateString(idea.date))
                            .font(.system(size: screenHeight * 0.018))
                            .foregroundColor(Color("lineColor"))
                    }
                    
                    VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                        ForEach(idea.blocks) { block in
                            if !block.content.isEmpty {
                                VStack(alignment: .leading, spacing: screenHeight * 0.003) {
                                    Text(block.type.rawValue)
                                        .font(.system(size: screenHeight * 0.014, weight: .semibold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    
                                    Text(block.content)
                                        .font(.system(size: screenHeight * 0.013))
                                        .foregroundColor(.white.opacity(0.8))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: screenHeight * 0.12, alignment: .top)
                    .clipped()
                    
                    Spacer(minLength: 0)
                }
                .padding(screenWidth * 0.03)
                .frame(maxHeight: screenHeight * 0.2, alignment: .top)
                
                VStack {
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        Text("\(idea.status.icon) \(idea.status.rawValue)")
                            .font(.system(size: screenHeight * 0.016, weight: .semibold))
                            .foregroundColor(statusColor(idea.status))
                            .padding(screenWidth * 0.05)
                    }
                }
            }
            .background(Color.black)
            .offset(x: offset)
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onChanged { value in
                        if abs(value.translation.width) > abs(value.translation.height) * 1.5 {
                            if !isDragging {
                                isDragging = true
                                if !isOpen {
                                    onOpen()
                                }
                            }
                            if value.translation.width < 0 {
                                offset = max(value.translation.width, -deleteButtonWidth - 20)
                            } else if offset < 0 {
                                offset = min(value.translation.width + (-deleteButtonWidth), 0)
                            }
                        }
                    }
                    .onEnded { value in
                        isDragging = false
                        if abs(value.translation.width) > abs(value.translation.height) * 1.5 {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                if value.translation.width < openThreshold && offset > -deleteButtonWidth / 2 {
                                    offset = -deleteButtonWidth
                                    onOpen()
                                } else if offset < -deleteButtonWidth / 2 {
                                    offset = -deleteButtonWidth
                                } else {
                                    offset = 0
                                    onClose()
                                }
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                if offset < -deleteButtonWidth / 2 {
                                    offset = -deleteButtonWidth
                                } else {
                                    offset = 0
                                    onClose()
                                }
                            }
                        }
                    }
            )
            .onTapGesture {
                if offset < 0 {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        offset = 0
                        onClose()
                    }
                } else {
                    onTap()
                }
            }
        }
        .clipped()
        .onChange(of: isOpen) { newValue in
            if !newValue && !isDeleting {
                withAnimation(.easeInOut(duration: 0.25)) {
                    offset = 0
                }
            }
        }
    }
    
    private func statusColor(_ status: IdeaStatus) -> Color {
        switch status {
        case .draft: return .gray
        case .checking: return .green
        case .postponed: return .orange
        }
    }
    
    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}
