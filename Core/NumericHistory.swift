import Foundation

/// Fixed question identity; increment the revision if a bundled numerical question changes.
public struct NumericAttempt: Codable, Equatable, Sendable {
    public let timestamp: Date
    public let isCorrect: Bool
    public let assisted: Bool
}

public struct NumericHistory: Codable, Equatable, Sendable {
    public let lesson: LessonID
    public let revision: Int
    public private(set) var attempts: [NumericAttempt]

    public init(lesson: LessonID, revision: Int = 1) {
        self.lesson = lesson
        self.revision = revision
        attempts = []
    }

    /// Invalid input is never a graded attempt. No raw response text is retained.
    @discardableResult
    public mutating func record(_ result: NumericResult, assisted: Bool, now: Date = Date()) -> Bool {
        guard result != .invalid else { return false }
        attempts.append(.init(timestamp: now, isCorrect: result == .correct, assisted: assisted))
        return true
    }
}

public struct NumericReview: Equatable, Sendable {
    public let lesson: LessonID
    public let attemptCount: Int
    public let independentCorrectCount: Int
    public let status: ReviewStatus

    public init(lesson: LessonID, history: NumericHistory?, now: Date = Date(), unavailable: Bool = false) {
        self.lesson = lesson
        let attempts = history?.attempts ?? []
        attemptCount = attempts.count
        independentCorrectCount = attempts.filter { $0.isCorrect && !$0.assisted }.count
        if unavailable {
            status = .unavailable
        } else if let last = attempts.last {
            status = last.isCorrect && !last.assisted && now < last.timestamp.addingTimeInterval(LessonProgress.reviewInterval)
                ? .recentlyCorrect : .reviewNeeded
        } else {
            status = .notStarted
        }
    }
}

/// Separate from existing conversation and choice history. Never overwrites corrupt or
/// mismatched records implicitly. Call remove explicitly to reset only numeric practice.
public struct LocalNumericStore: Sendable {
    public let directory: URL

    public init(directory: URL) { self.directory = directory }

    public static var applicationSupport: LocalNumericStore {
        .init(directory: LocalSessionStore.applicationSupport.directory.appendingPathComponent("NumericPractice", isDirectory: true))
    }

    private func url(_ lesson: LessonID) -> URL {
        directory.appendingPathComponent(lesson.rawValue + "-v1.json")
    }

    public func load(_ lesson: LessonID) throws -> NumericHistory? {
        let data: Data
        do { data = try Data(contentsOf: url(lesson)) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileReadNoSuchFileError { return nil }
        let record = try JSONDecoder().decode(NumericHistory.self, from: data)
        guard record.lesson == lesson, record.revision == 1 else { throw StoreError.identityMismatch }
        return record
    }

    @discardableResult
    public func append(_ result: NumericResult, lesson: LessonID, assisted: Bool, now: Date = Date()) throws -> NumericHistory? {
        guard NumericPractice.exercise(for: lesson) != nil else { throw StoreError.noExercise }
        var record = try load(lesson) ?? NumericHistory(lesson: lesson)
        guard record.record(result, assisted: assisted, now: now) else { return nil }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(record).write(to: url(lesson), options: .atomic)
        return record
    }

    public func remove(_ lesson: LessonID) throws {
        do { try FileManager.default.removeItem(at: url(lesson)) }
        catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileNoSuchFileError { return }
    }

    public func reviews(now: Date = Date()) -> [NumericReview] {
        LessonID.allCases.filter { NumericPractice.exercise(for: $0) != nil }.map { lesson in
            do { return NumericReview(lesson: lesson, history: try load(lesson), now: now) }
            catch { return NumericReview(lesson: lesson, history: nil, now: now, unavailable: true) }
        }
    }

    public enum StoreError: Error { case identityMismatch, noExercise }
}
