import Foundation
import Combine
import ClassroomCore

@MainActor
final class ChatViewModel: ObservableObject {
    @Published private(set) var messages: [ChatMessage] = []
    @Published private(set) var isAITyping = false
    @Published private(set) var showAnswer = false

    private let service: any LessonService
    private var currentTopic: Topic?
    private var request: Task<Void, Never>?
    private var generation = UUID()

    init(service: any LessonService = OfflineLessonService()) {
        self.service = service
    }

    func startLesson(topic: Topic, teacher: Teacher) {
        stop()
        currentTopic = topic
        showAnswer = false
        messages = [ChatMessage(text: "授業「\(topic.name)」を開始します。オフライン教材モードです。", sender: .system)]
        respond(topic: topic, feedback: .start, text: "")
    }

    @discardableResult
    func sendMessage(text: String, tag: UnderstandingTag, teacher: Teacher) -> Bool {
        guard let topic = currentTopic, !isAITyping else { return false }
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard tag != .question || !clean.isEmpty else { return false }
        guard clean.count <= 1000 else { return false }
        messages.append(ChatMessage(text: clean.isEmpty ? "(\(tag.rawValue))" : clean, sender: .student))
        let feedback: LessonFeedback
        switch tag {
        case .understood: feedback = .understood
        case .soSo: feedback = .unsure
        case .notUnderstood: feedback = .confused
        case .question: feedback = .question
        }
        showAnswer = false
        respond(topic: topic, feedback: feedback, text: clean)
        return true
    }

    func revealAnswer() {
        guard showAnswer, let topic = currentTopic else { return }
        messages.append(ChatMessage(text: PhysicsLesson.lesson(topic.id).answer, sender: .tutor))
        showAnswer = false
    }

    func stop() {
        generation = UUID()
        request?.cancel()
        request = nil
        isAITyping = false
    }

    private func respond(topic: Topic, feedback: LessonFeedback, text: String) {
        generation = UUID()
        let token = generation
        isAITyping = true
        let service = self.service
        request = Task { [weak self] in
            do {
                let result = try await service.response(for: topic.id, feedback: feedback, freeText: text)
                guard let self, self.generation == token, !Task.isCancelled else { return }
                self.messages.append(ChatMessage(text: result, sender: .tutor))
                if case .understood = feedback { self.showAnswer = true }
                self.isAITyping = false
                self.request = nil
            } catch {
                guard let self, self.generation == token, !Task.isCancelled else { return }
                self.messages.append(ChatMessage(text: "教材を表示できませんでした。授業を開き直してお試しください。", sender: .system))
                self.isAITyping = false
                self.request = nil
            }
        }
    }
}
