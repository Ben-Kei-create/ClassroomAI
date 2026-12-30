import Foundation
import Combine
import ClassroomCore

@MainActor
final class ChatViewModel: ObservableObject {
    @Published private(set) var session: LessonSession?
    @Published private(set) var isAITyping = false
    @Published private(set) var errorMessage: String?
    var messages: [ChatMessage] { session?.messages ?? [] }
    var showAnswer: Bool { session?.showAnswer ?? false }
    var canRetry: Bool { session?.pending != nil && !isAITyping }
    var canSend: Bool { session != nil && session?.pending == nil && !isAITyping }

    private let service: any LessonService
    private let store: LocalSessionStore
    private var currentTopic: Topic?
    private var request: Task<Void, Never>?
    private var generation = UUID()

    init(service: any LessonService = OfflineLessonService(), store: LocalSessionStore? = nil) {
        self.service = service
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        self.store = store ?? LocalSessionStore(directory: support.appendingPathComponent("ClassroomAI", isDirectory: true))
    }

    func startLesson(topic: Topic, teacher: Teacher) {
        stop()
        currentTopic = topic
        session = nil
        errorMessage = nil
        do {
            if let existing = try store.load(topic.id) {
                session = existing
            } else {
                let fresh = LessonSession(lesson: topic.id, title: topic.name)
                try store.save(fresh)
                session = fresh
            }
            retry()
        } catch {
            errorMessage = "履歴を読み込めませんでした。データを上書きしません。再読込するか履歴を削除してください。"
        }
    }

    @discardableResult
    func sendMessage(text: String, tag: UnderstandingTag, teacher: Teacher) -> Bool {
        guard canSend, var candidate = session else { return false }
        let feedback: LessonFeedback
        switch tag {
        case .understood: feedback = .understood
        case .soSo: feedback = .unsure
        case .notUnderstood: feedback = .confused
        case .question: feedback = .question
        }
        guard candidate.queue(feedback: feedback, rawText: text, displayTag: tag.rawValue),
              persist(candidate) else { return false }
        retry()
        return true
    }

    func answerChoice(_ id: String) {
        guard var candidate = session, candidate.attempt(choiceID: id) else { return }
        _ = persist(candidate)
    }

    func revealAnswer() {
        guard var candidate = session, candidate.reveal() else { return }
        _ = persist(candidate)
    }

    func resetLesson(teacher: Teacher) {
        guard let topic = currentTopic else { return }
        stop()
        do {
            try store.remove(topic.id)
            startLesson(topic: topic, teacher: teacher)
        } catch {
            errorMessage = "履歴の削除に失敗しました。履歴は保持されています。"
        }
    }

    func stop() {
        generation = UUID()
        request?.cancel()
        request = nil
        isAITyping = false
    }

    func retry() {
        guard let session, let pending = session.pending, !isAITyping else { return }
        generation = UUID()
        let token = generation
        isAITyping = true
        errorMessage = nil
        let service = self.service
        request = Task { [weak self] in
            do {
                let result = try await service.response(for: session.lesson, feedback: pending.feedback, freeText: pending.text)
                guard let self, self.generation == token, !Task.isCancelled,
                      var candidate = self.session else { return }
                if candidate.finish(result) { _ = self.persist(candidate) }
                self.isAITyping = false
                self.request = nil
            } catch {
                guard let self, self.generation == token, !Task.isCancelled else { return }
                self.errorMessage = "教材を表示できませんでした。再試行してください。"
                self.isAITyping = false
                self.request = nil
            }
        }
    }

    private func persist(_ candidate: LessonSession) -> Bool {
        do {
            try store.save(candidate)
            session = candidate
            errorMessage = nil
            return true
        } catch {
            errorMessage = "履歴を保存できませんでした。もう一度お試しください。"
            return false
        }
    }
}
