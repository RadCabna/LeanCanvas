import SwiftUI

struct IdeasArchiveView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CanvasViewModel.shared
    @State private var showNewIdeaOption = false
    @State private var showCanvasEditor = false
    @State private var selectedIdea: LeanCanvasIdea?
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: 20))
                    }
                    
                    Spacer()
                    
                    Text("Мои идеи")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {
                        showNewIdeaOption = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(.yellow)
                            .font(.system(size: 20, weight: .bold))
                    }
                }
                .padding()
                
                if viewModel.ideas.isEmpty {
                    Spacer()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "lightbulb")
                            .font(.system(size: 80))
                            .foregroundColor(.gray)
                        
                        Text("Пока нет идей")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.gray)
                        
                        Text("Создайте свою первую идею!")
                            .font(.system(size: 16))
                            .foregroundColor(.gray.opacity(0.7))
                    }
                    
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(viewModel.ideas) { idea in
                                IdeaCardView(idea: idea)
                                    .onTapGesture {
                                        selectedIdea = idea
                                        showCanvasEditor = true
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .sheet(isPresented: $showNewIdeaOption) {
            TimerOptionView(
                onStart: { withTimer in
                    viewModel.createNewIdea(withTimer: withTimer)
                    if let newIdea = viewModel.currentIdea {
                        selectedIdea = newIdea
                    }
                    showNewIdeaOption = false
                    showCanvasEditor = true
                },
                onCancel: {
                    showNewIdeaOption = false
                }
            )
        }
        .fullScreenCover(isPresented: $showCanvasEditor) {
            if let selectedIdea = selectedIdea {
                CanvasEditorView(idea: selectedIdea)
            }
        }
    }
}

struct IdeaCardView: View {
    let idea: LeanCanvasIdea
    @StateObject private var viewModel = CanvasViewModel.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(idea.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(idea.status.icon) \(idea.status.rawValue)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(statusColor(idea.status))
            }
            
            Text(dateString(idea.date))
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Divider()
                .background(Color.gray.opacity(0.3))
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(idea.previewBlocks) { block in
                    if !block.content.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(block.type.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.yellow)
                            
                            Text(block.content)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.8))
                                .lineLimit(2)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.gray.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                viewModel.deleteIdea(idea)
            } label: {
                Label("Удалить", systemImage: "trash")
            }
            
            Button {
                viewModel.archiveIdea(idea)
            } label: {
                Label("Отложить", systemImage: "archivebox")
            }
            .tint(.orange)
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
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }
}
