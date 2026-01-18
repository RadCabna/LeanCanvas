import Foundation
import SwiftUI

class CanvasViewModel: ObservableObject {
    @Published var ideas: [LeanCanvasIdea] = []
    @Published var currentIdea: LeanCanvasIdea?
    
    static let shared = CanvasViewModel()
    
    private let saveKey = "SavedIdeas"
    private let initialChallengeKey = "HasShownInitialChallenge"
    
    var hasShownInitialChallenge: Bool {
        get {
            UserDefaults.standard.bool(forKey: initialChallengeKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: initialChallengeKey)
        }
    }
    
    init() {
        loadIdeas()
    }
    
    func createNewIdea(withTimer: Bool = false) {
        let idea = LeanCanvasIdea(isTimerChallenge: withTimer)
        currentIdea = idea
    }
    
    func saveCurrentIdea() {
        guard var idea = currentIdea else { return }
        
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index] = idea
        } else {
            ideas.insert(idea, at: 0)
        }
        
        saveIdeas()
    }
    
    func deleteIdea(_ idea: LeanCanvasIdea) {
        ideas.removeAll { $0.id == idea.id }
        saveIdeas()
    }
    
    func archiveIdea(_ idea: LeanCanvasIdea) {
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index].status = .postponed
            saveIdeas()
        }
    }
    
    func updateBlock(type: BlockType, content: String) {
        guard var idea = currentIdea else { return }
        if let index = idea.blocks.firstIndex(where: { $0.type == type }) {
            idea.blocks[index].content = content
            currentIdea = idea
        }
    }
    
    func updateIdea(_ idea: LeanCanvasIdea) {
        if let index = ideas.firstIndex(where: { $0.id == idea.id }) {
            ideas[index] = idea
            saveIdeas()
        }
    }
    
    private func saveIdeas() {
        if let encoded = try? JSONEncoder().encode(ideas) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadIdeas() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([LeanCanvasIdea].self, from: data) {
            ideas = decoded
        }
    }
}
