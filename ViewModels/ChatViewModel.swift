// MARK: - ViewModels/ChatViewModel.swift
// ChatViewの状態とロジックを管理するViewModel

import Foundation
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    
    @Published var messages: [ChatMessage] = []
    @Published var isAITyping: Bool = false
    
    private let aiService = AIService()
    private var currentTopic: Topic?
    
    func startLesson(topic: Topic, teacher: Teacher) {
        self.currentTopic = topic
        messages.removeAll()
        messages.append(ChatMessage(text: "授業「\(topic.name)」を開始します。", sender: .system))
        
        // 最初のAIメッセージを生成
        Task {
            isAITyping = true
            // 最初のプロンプトはシステムが用意したものを使う
            let initialAnswer = StudentAnswer(tag: .understood, freeText: "よろしくお願いします。")
            // Viewから渡されたteacherを反映
            let response = await aiService.generateResponse(topic: topic, history: messages, studentAnswer: initialAnswer, teacher: teacher)
            isAITyping = false
            messages.append(ChatMessage(text: response, sender: .ai))
        }
    }
    
    func sendMessage(text: String, tag: UnderstandingTag, teacher: Teacher) {
        guard let topic = currentTopic else { return }
        
        let studentMessage = ChatMessage(text: text.isEmpty ? "(\(tag.rawValue))" : text, sender: .student)
        messages.append(studentMessage)
        
        let studentAnswer = StudentAnswer(tag: tag, freeText: text)
        
        isAITyping = true
        
        Task {
            let response = await aiService.generateResponse(
                topic: topic,
                history: messages,
                studentAnswer: studentAnswer,
                teacher: teacher
            )
            isAITyping = false
            let aiMessage = ChatMessage(text: response, sender: .ai)
            messages.append(aiMessage)
        }
    }
}