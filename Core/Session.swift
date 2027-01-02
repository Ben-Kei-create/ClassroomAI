import Foundation

public enum Sender: String, Codable, Sendable {
    case student, tutor, system
}

public struct ChatMessage: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let text: String
    public let sender: Sender
    public let timestamp: Date

    public init(text: String, sender: Sender, id: UUID = UUID(), timestamp: Date = Date()) {
        self.id = id
        self.text = text
        self.sender = sender
        self.timestamp = timestamp
    }
}

public struct PendingTurn: Codable, Equatable, Sendable {
    public let feedback: LessonFeedback
    public let text: String

    public init(feedback: LessonFeedback, text: String) {
        self.feedback = feedback
        self.text = text
    }
}

/// Only one local conversation per lesson. No remote identity or synchronization.
public struct LessonSession: Codable, Equatable, Sendable {
    public let lesson: LessonID
    public private(set) var messages: [ChatMessage]
    public private(set) var pending: PendingTurn?
    public private(set) var showAnswer: Bool
    public private(set) var revealedAnswer: Bool
    public private(set) var updatedAt: Date
    // Optional for backwards-compatible decoding of existing session files.
    public private(set) var checkAttempts: [CheckAttempt]?

    public init(lesson: LessonID, title: String, now: Date = Date()) {
        self.lesson = lesson
        self.messages = [.init(text: "授業「\(title)」を開始します。オフライン教材モードです。", sender: .system, timestamp: now)]
        self.pending = .init(feedback: .start, text: "")
        self.showAnswer = false
        self.revealedAnswer = false
        self.updatedAt = now
        self.checkAttempts = nil
    }

    @discardableResult
    public mutating func queue(feedback: LessonFeedback, rawText: String, displayTag: String, now: Date = Date()) -> Bool {
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard pending == nil, feedback != .start, text.count <= 1000,
              feedback != .question || !text.isEmpty else { return false }
        messages.append(.init(text: text.isEmpty ? "(\(displayTag))" : text, sender: .student, timestamp: now))
        pending = .init(feedback: feedback, text: text)
        showAnswer = false
        updatedAt = now
        return true
    }

    @discardableResult
    public mutating func finish(_ response: String, now: Date = Date()) -> Bool {
        guard let turn = pending else { return false }
        messages.append(.init(text: response, sender: .tutor, timestamp: now))
        showAnswer = turn.feedback == .understood
        pending = nil
        updatedAt = now
        return true
    }

    /// Deterministic evaluation only for the bundled choice question.
    @discardableResult
    public mutating func attempt(choiceID: String, now: Date = Date()) -> Bool {
        guard showAnswer, pending == nil,
              let choice = LessonCheck.check(for: lesson).choices.first(where: { $0.id == choiceID }) else { return false }
        var history = checkAttempts ?? []
        // Ignore a rapidly repeated tap; different answers still allowed after feedback.
        if let last = history.last, last.choiceID == choiceID, now.timeIntervalSince(last.timestamp) < 0.5 { return false }
        history.append(CheckAttempt(choiceID: choice.id, isCorrect: choice.isCorrect, timestamp: now))
        checkAttempts = history
        messages.append(.init(text: choice.text, sender: .student, timestamp: now))
        messages.append(.init(text: (choice.isCorrect ? "正解：" : "ヒント：") + choice.feedback, sender: .tutor, timestamp: now))
        if choice.isCorrect {
            showAnswer = false
            revealedAnswer = true
        }
        updatedAt = now
        return true
    }

    @discardableResult
    public mutating func reveal(now: Date = Date()) -> Bool {
        guard showAnswer, pending == nil,
              let content = try? CurriculumCatalog.bundledResult.get().topic(lesson)?.content else { return false }
        messages.append(.init(text: content.answer, sender: .tutor, timestamp: now))
        showAnswer = false
        revealedAnswer = true
        updatedAt = now
        return true
    }
}

public struct CheckAttempt: Codable, Equatable, Sendable {
    public let choiceID: String
    public let isCorrect: Bool
    public let timestamp: Date
}

/// Atomic per-lesson file writes; errors are surfaced, never silently overwrite corrupt data.
public struct LocalSessionStore: Sendable {
    public let directory: URL
    public init(directory: URL) { self.directory = directory }
    private func url(for id: LessonID) -> URL {
        directory.appendingPathComponent(id.rawValue + ".json")
    }

    public func load(_ id: LessonID) throws -> LessonSession? {
        let data: Data
        do { data = try Data(contentsOf: url(for: id)) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError { return nil }
        let session = try JSONDecoder().decode(LessonSession.self, from: data)
        guard session.lesson == id else {
            throw StoreError.incorrectLesson
        }
        return session
    }

    public func save(_ session: LessonSession) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(session).write(to: url(for: session.lesson), options: .atomic)
    }

    public func remove(_ id: LessonID) throws {
        do { try FileManager.default.removeItem(at: url(for: id)) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileNoSuchFileError { return }
    }

    public enum StoreError: Error { case incorrectLesson }
}
