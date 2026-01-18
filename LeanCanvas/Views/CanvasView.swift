import SwiftUI

struct CanvasView: View {
    @StateObject private var viewModel = CanvasViewModel.shared
    @State private var selectedBlock: BlockType?
    @State private var editingContent = ""
    @State private var showCustomInput = false
    @State private var showSaveDialog = false
    @State private var showConfirmDialog = false
    @State private var showChallengeDialog = false
    @State private var showTimeUpDialog = false
    @State private var ideaName = "Untitled Idea"
    @State private var isChallenge = false
    @State private var timeRemaining = 600
    @State private var timerPaused = false
    @State private var timerExpanded = false
    @State private var isStatusExpanded = false
    @State private var timer: Timer?
    
    var gridLayout: [GridItem] {
        [
            GridItem(.flexible(), spacing: screenWidth * 0.02),
            GridItem(.flexible(), spacing: screenWidth * 0.02),
            GridItem(.flexible(), spacing: screenWidth * 0.02)
        ]
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    LazyVGrid(columns: gridLayout, spacing: screenWidth * 0.02) {
                        ForEach(BlockType.allCases, id: \.self) { blockType in
                            IdeaFrameView(
                                blockType: blockType,
                                content: getBlockContent(blockType),
                                onTap: {
                                    selectedBlock = blockType
                                    editingContent = getBlockContent(blockType)
                                    showCustomInput = true
                                }
                            )
                            .opacity(showCustomInput || timerExpanded || isStatusExpanded ? 0.3 : 1.0)
                            .disabled(showCustomInput)
                        }
                    }
                    .padding(screenWidth * 0.02)
                    .padding(.top, screenHeight * 0.17)
                }
                .overlay(
                    VStack {
                        HStack {
                            Spacer()
                            
                            if isChallenge && viewModel.currentIdea != nil {
                                TimerView(
                                    timeRemaining: $timeRemaining,
                                    isPaused: $timerPaused,
                                    isExpanded: $timerExpanded,
                                    onStatusChange: { newStatus in
                                        if var currentIdea = viewModel.currentIdea {
                                            currentIdea.status = newStatus
                                            viewModel.currentIdea = currentIdea
                                            if newStatus == .checking {
                                                stopTimer()
                                                isChallenge = false
                                            }
                                        }
                                    }
                                )
                            } else if let idea = viewModel.currentIdea {
                                StatusPicker(
                                    selectedStatus: Binding(
                                        get: { idea.status },
                                        set: { newStatus in
                                            if var currentIdea = viewModel.currentIdea {
                                                currentIdea.status = newStatus
                                                viewModel.currentIdea = currentIdea
                                            }
                                        }
                                    ),
                                    isExpanded: $isStatusExpanded
                                )
                            }
                            
                            Spacer()
                        }
                        .padding(.top, screenHeight * 0.12)
                        
                        Spacer()
                    }
                    , alignment: .top
                )
                
                Button(action: {
                    showSaveDialog = true
                }) {
                    Image("saveIdeaButton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.7)
                }
                .padding(.vertical, screenHeight * 0.02)
                .opacity(showCustomInput ? 0.3 : 1.0)
                .disabled(showCustomInput)
            }
            
            if showCustomInput, let blockType = selectedBlock {
                CustomTextInputView(
                    blockType: blockType,
                    text: $editingContent,
                    onClose: {
                        viewModel.updateBlock(type: blockType, content: editingContent)
                        showCustomInput = false
                    }
                )
            }
            
            if showSaveDialog {
                SaveIdeaDialog(
                    ideaName: $ideaName,
                    onSave: {
                        if var idea = viewModel.currentIdea {
                            idea.name = ideaName
                            viewModel.currentIdea = idea
                            viewModel.saveCurrentIdea()
                        }
                        showSaveDialog = false
                    },
                    onCancel: {
                        showSaveDialog = false
                    }
                )
            }
            
            if showConfirmDialog {
                ConfirmDialog(
                    title: "Create New Idea?",
                    message: "Do you want to clear the current idea and create a new one?",
                    confirmText: "Yes",
                    cancelText: "Cancel",
                    onConfirm: {
                        showConfirmDialog = false
                        showChallengeDialog = true
                    },
                    onCancel: {
                        showConfirmDialog = false
                    }
                )
            }
            
            if showChallengeDialog {
                ChallengeDialog(
                    isChallenge: $isChallenge,
                    onStart: { withChallenge in
                        viewModel.createNewIdea()
                        ideaName = "Untitled Idea"
                        isChallenge = withChallenge
                        if withChallenge {
                            startTimer()
                        }
                        showChallengeDialog = false
                    }
                )
            }
            
            if showTimeUpDialog {
                TimeUpDialog(
                    onSave: {
                        showTimeUpDialog = false
                        showSaveDialog = true
                        stopTimer()
                        isChallenge = false
                    },
                    onContinue: {
                        showTimeUpDialog = false
                        isChallenge = false
                    }
                )
            }
            
            Image("topFrame")
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
                .overlay(
                    HStack(alignment: .bottom) {
                        Text(viewModel.currentIdea?.name ?? "Untitled Idea")
                            .font(.system(size: screenHeight * 0.022, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button(action: {
                            showConfirmDialog = true
                        }) {
                            Image("newIdeaButton")
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight * 0.04)
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.05)
                    .padding(.bottom, screenHeight * 0.015)
                    , alignment: .bottom
                )
        }
        .onAppear {
            if viewModel.currentIdea == nil {
                viewModel.createNewIdea()
                if !viewModel.hasShownInitialChallenge {
                    viewModel.hasShownInitialChallenge = true
                    showChallengeDialog = true
                }
            }
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func getBlockContent(_ type: BlockType) -> String {
        viewModel.currentIdea?.blocks.first(where: { $0.type == type })?.content ?? ""
    }
    
    private func startTimer() {
        timeRemaining = 600
        timerPaused = false
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if !timerPaused {
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    stopTimer()
                    showTimeUpDialog = true
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

struct IdeaFrameView: View {
    let blockType: BlockType
    let content: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Image("ideaFrame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.19)
                
                VStack(spacing: screenHeight * 0.01) {
                    Text(blockType.rawValue)
                        .font(.system(size: screenHeight * 0.018, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, screenWidth * 0.02)
                        .padding(.top, screenHeight * 0.025)
                    
                    if !content.isEmpty {
                        Text(content)
                            .font(.system(size: screenHeight * 0.015))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(4)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, screenWidth * 0.03)
                    }
                    
                    Spacer()
                }
            }
            .aspectRatio(1, contentMode: .fit)
        }
    }
}

struct BlockEditView: View {
    let blockType: BlockType
    @Binding var content: String
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: screenHeight * 0.025) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: screenHeight * 0.025))
                    }
                    
                    Spacer()
                }
                .padding(screenWidth * 0.05)
                
                Text(blockType.rawValue)
                    .font(.system(size: screenHeight * 0.03, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, screenWidth * 0.05)
                
                TextEditor(text: $content)
                    .frame(height: screenHeight * 0.25)
                    .padding(screenWidth * 0.03)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(screenWidth * 0.03)
                    .foregroundColor(.white)
                    .padding(.horizontal, screenWidth * 0.05)
                
                Text("\(content.count)/200")
                    .foregroundColor(.gray)
                    .font(.system(size: screenHeight * 0.018))
                
                Spacer()
                
                Button(action: {
                    onSave()
                }) {
                    Text("Save")
                        .font(.system(size: screenHeight * 0.022, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: screenHeight * 0.06)
                        .background(Color.yellow)
                        .cornerRadius(screenWidth * 0.03)
                }
                .padding(screenWidth * 0.05)
            }
        }
    }
}
