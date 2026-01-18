import Foundation

enum IdeaStatus: String, Codable {
    case draft = "Draft"
    case checking = "Reviewing"
    case postponed = "Paused"
    
    var icon: String {
        switch self {
        case .draft: return "⚪"
        case .checking: return "✅"
        case .postponed: return "⏸️"
        }
    }
}

enum BlockType: String, CaseIterable, Codable {
    case problems = "Problems"
    case solutions = "Solutions"
    case uniqueValue = "Unique Value Proposition"
    case customerSegments = "Customer Segments"
    case channels = "Channels"
    case revenueStreams = "Revenue Streams"
    case unfairAdvantage = "Unfair Advantage"
    case keyMetrics = "Key Metrics"
    case costStructure = "Cost Structure"
}

struct CanvasBlock: Identifiable, Codable {
    let id: UUID
    let type: BlockType
    var content: String
    
    init(type: BlockType, content: String = "") {
        self.id = UUID()
        self.type = type
        self.content = content
    }
}

struct LeanCanvasIdea: Identifiable, Codable {
    let id: UUID
    var name: String
    var date: Date
    var status: IdeaStatus
    var blocks: [CanvasBlock]
    var isTimerChallenge: Bool
    var timeRemaining: Int?
    
    init(name: String = "Untitled Idea", isTimerChallenge: Bool = false) {
        self.id = UUID()
        self.name = name
        self.date = Date()
        self.status = .draft
        self.isTimerChallenge = isTimerChallenge
        self.timeRemaining = nil
        self.blocks = BlockType.allCases.map { CanvasBlock(type: $0) }
    }
    
    var previewBlocks: [CanvasBlock] {
        blocks.filter { 
            $0.type == .problems || $0.type == .solutions || $0.type == .uniqueValue 
        }
    }
}
