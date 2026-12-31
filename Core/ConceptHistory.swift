import Foundation

/// A completed, explicitly saved run of the versioned fixed question bank.
public struct ConceptRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let savedAt: Date
    public let bankRevision: Int
    public let answers: [String: String]

    public init?(run: ConceptQuizRun, now: Date = Date()) {
        guard run.completed else { return nil }
        id = run.id
        savedAt = now
        bankRevision = 1
        answers = run.answers
        guard isValid else { return nil }
    }

    public var isValid: Bool {
        let bank = ConceptQuestion.bank
        return bankRevision == 1 && answers.count == bank.count &&
            bank.allSatisfy { question in
                guard let answer = answers[question.id] else { return false }
                return question.choices.contains { $0.id == answer }
            }
    }

    public var correctCount: Int {
        ConceptQuestion.bank.filter { question in
            question.choices.contains { $0.id == answers[question.id] && $0.isCorrect }
        }.count
    }

    public var missedLessons: [LessonID] {
        ConceptQuestion.bank.filter { question in
            question.choices.contains { $0.id == answers[question.id] && !$0.isCorrect }
        }.map(\.lesson)
    }
}

/// Independent local archive. Never silently replaces unreadable or invalid history.
public struct LocalConceptStore: Sendable {
    public let directory: URL
    public init(directory: URL) { self.directory = directory }

    public static var applicationSupport: LocalConceptStore {
        .init(directory: LocalSessionStore.applicationSupport.directory.appendingPathComponent("ConceptQuiz", isDirectory: true))
    }

    private var url: URL { directory.appendingPathComponent("completed-v1.json") }

    public func load() throws -> [ConceptRecord] {
        let data: Data
        do { data = try Data(contentsOf: url) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError { return [] }
        let records = try JSONDecoder().decode([ConceptRecord].self, from: data)
        guard records.allSatisfy(\.isValid), Set(records.map(\.id)).count == records.count else {
            throw StoreError.invalidHistory
        }
        return records
    }

    @discardableResult
    public func save(_ record: ConceptRecord) throws -> [ConceptRecord] {
        guard record.isValid else { throw StoreError.invalidHistory }
        var records = try load()
        if let existing = records.first(where: { $0.id == record.id }) {
            // Same run cannot add a second result, even if retried after an uncertain write.
            guard existing.answers == record.answers else { throw StoreError.invalidHistory }
            return records
        }
        records.append(record)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(records).write(to: url, options: .atomic)
        return records
    }

    public func removeAll() throws {
        do { try FileManager.default.removeItem(at: url) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileNoSuchFileError { return }
    }

    public enum StoreError: Error { case invalidHistory }
}
