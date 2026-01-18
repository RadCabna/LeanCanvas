import SwiftUI
import PDFKit

struct CanvasEditorView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CanvasViewModel.shared
    let idea: LeanCanvasIdea
    
    @State private var selectedBlock: BlockType?
    @State private var editingContent = ""
    @State private var showCustomInput = false
    @State private var showSaveDialog = false
    @State private var timeRemaining = 600
    @State private var timerPaused = false
    @State private var timerExpanded = false
    @State private var isStatusExpanded = false
    @State private var timer: Timer?
    @State private var currentIdea: LeanCanvasIdea
    
    init(idea: LeanCanvasIdea) {
        self.idea = idea
        _currentIdea = State(initialValue: idea)
    }
    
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
            
            ScrollView {
                LazyVGrid(columns: gridLayout, spacing: screenWidth * 0.02) {
                    ForEach(BlockType.allCases, id: \.self) { blockType in
                        IdeaFrameViewEditor(
                            blockType: blockType,
                            content: getBlockContent(blockType),
                            onTap: {
                                selectedBlock = blockType
                                editingContent = getBlockContent(blockType)
                                showCustomInput = true
                            }
                        )
                        .opacity(showCustomInput || timerExpanded || isStatusExpanded ? 0.3 : 1.0)
                        .disabled(showCustomInput || timerExpanded || isStatusExpanded)
                    }
                }
                .padding(.horizontal, screenWidth * 0.02)
                .padding(.top, screenHeight * 0.17)
                .padding(.bottom, screenHeight * 0.02)
                
                Button(action: {
                    saveIdea()
                }) {
                    Image("saveIdeaButton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.7)
                }
                .opacity(showCustomInput || timerExpanded || isStatusExpanded ? 0.3 : 1.0)
                .disabled(showCustomInput || timerExpanded || isStatusExpanded)
                .padding(.vertical, screenHeight * 0.02)
            }
            
            Image("topFrame")
                .resizable()
                .scaledToFill()
                .frame(height: screenHeight * 0.1)
                .ignoresSafeArea()
                .overlay(
                    HStack(alignment: .bottom) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: screenHeight * 0.025, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        
                        Text(currentIdea.name)
                            .font(.system(size: screenHeight * 0.022, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.leading, screenWidth * 0.02)
                        
                        Spacer()
                        
                        Button(action: {
                            exportToPDF()
                        }) {
                            Image("pdfButton")
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight * 0.04)
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.05)
                    .padding(.bottom, screenHeight * 0.01)
                    , alignment: .bottom
                )
            
            VStack {
                if currentIdea.isTimerChallenge {
                    TimerView(
                        timeRemaining: $timeRemaining,
                        isPaused: $timerPaused,
                        isExpanded: $timerExpanded,
                        onStatusChange: { newStatus in
                            currentIdea.status = newStatus
                            if newStatus == .postponed {
                                stopTimer()
                            } else if newStatus == .checking {
                                stopTimer()
                                timeRemaining = 0
                            }
                        }
                    )
                    .padding(.horizontal, screenWidth * 0.05)
                } else {
                    StatusPicker(
                        selectedStatus: Binding(
                            get: { currentIdea.status },
                            set: { newStatus in currentIdea.status = newStatus }
                        ),
                        isExpanded: $isStatusExpanded
                    )
                    .padding(.horizontal, screenWidth * 0.05)
                }
            }
            .padding(.top, screenHeight * 0.12)
            
            if showCustomInput, let block = selectedBlock {
                CustomTextInputView(
                    blockType: block,
                    text: $editingContent,
                    onClose: {
                        updateBlock(type: block, content: editingContent)
                        showCustomInput = false
                    }
                )
            }
        }
        .background(Color.black)
        .ignoresSafeArea()
        .onAppear {
            if currentIdea.isTimerChallenge {
                if let savedTime = currentIdea.timeRemaining {
                    timeRemaining = savedTime
                }
                if !timerPaused && currentIdea.status != .postponed {
                    startTimer()
                }
            }
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func getBlockContent(_ type: BlockType) -> String {
        currentIdea.blocks.first(where: { $0.type == type })?.content ?? ""
    }
    
    private func updateBlock(type: BlockType, content: String) {
        if let index = currentIdea.blocks.firstIndex(where: { $0.type == type }) {
            currentIdea.blocks[index].content = content
        }
    }
    
    private func saveIdea() {
        viewModel.updateIdea(currentIdea)
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if !timerPaused && timeRemaining > 0 {
                timeRemaining -= 1
                currentIdea.timeRemaining = timeRemaining
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        currentIdea.timeRemaining = timeRemaining
    }
    
    private func exportToPDF() {
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 612, height: 792))
        
        let data = pdfRenderer.pdfData { context in
            context.beginPage()
            
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 16),
                .foregroundColor: UIColor.black
            ]
            let bodyAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.darkGray
            ]
            
            var yPosition: CGFloat = 40
            
            currentIdea.name.draw(at: CGPoint(x: 40, y: yPosition), withAttributes: titleAttributes)
            yPosition += 40
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMM d, yyyy"
            let dateString = dateFormatter.string(from: currentIdea.date)
            dateString.draw(at: CGPoint(x: 40, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 30
            
            let statusString = "\(currentIdea.status.icon) \(currentIdea.status.rawValue)"
            statusString.draw(at: CGPoint(x: 40, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 40
            
            for block in currentIdea.blocks {
                if !block.content.isEmpty {
                    block.type.rawValue.draw(at: CGPoint(x: 40, y: yPosition), withAttributes: headerAttributes)
                    yPosition += 25
                    
                    let contentRect = CGRect(x: 40, y: yPosition, width: 532, height: 1000)
                    let textSize = block.content.boundingRect(
                        with: CGSize(width: 532, height: CGFloat.infinity),
                        options: [.usesLineFragmentOrigin, .usesFontLeading],
                        attributes: bodyAttributes,
                        context: nil
                    )
                    
                    block.content.draw(in: contentRect, withAttributes: bodyAttributes)
                    yPosition += textSize.height + 20
                    
                    if yPosition > 720 {
                        context.beginPage()
                        yPosition = 40
                    }
                }
            }
        }
        
        let activityVC = UIActivityViewController(activityItems: [data], applicationActivities: nil)
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            activityVC.popoverPresentationController?.sourceView = window
            activityVC.popoverPresentationController?.sourceRect = CGRect(x: window.bounds.width / 2, y: window.bounds.height / 2, width: 0, height: 0)
            activityVC.popoverPresentationController?.permittedArrowDirections = []
        }
        
        var topController = window.rootViewController
        while let presented = topController?.presentedViewController {
            topController = presented
        }
        
        DispatchQueue.main.async {
            topController?.present(activityVC, animated: true)
        }
    }
}

struct IdeaFrameViewEditor: View {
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
