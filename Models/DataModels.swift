// MARK: - Models/DataModels.swift
// アプリケーションで利用するデータモデルを定義

import SwiftUI
import ClassroomCore

// MARK: - Coreの収録カリキュラム型
typealias Subject = CurriculumSubject
typealias Unit = CurriculumUnit
typealias Classroom = CurriculumClassroom
typealias Topic = CurriculumTopic

// MARK: - 先生のモデル
enum Teacher: String, CaseIterable, Identifiable {
    case logical = "論理的な先生"
    case friendly = "親しみやすい先生"
    case challenging = "挑戦的な先生"

    var id: String { self.rawValue }

    var icon: String {
        switch self {
        case .logical: return "brain.head.profile"
        case .friendly: return "face.smiling"
        case .challenging: return "flame"
        }
    }

    var bubbleColor: Color {
        switch self {
        case .logical: return .blue.opacity(0.8)
        case .friendly: return .green.opacity(0.8)
        case .challenging: return .orange.opacity(0.8)
        }
    }
    
    var personaPrompt: String {
        switch self {
        case .logical:
            return "あなたは高校物理を教える、非常に論理的で段階的な思考を持つ先生です。生徒の回答を分析し、知識の欠けている部分を的確に指摘し、補足説明をしてください。"
        case .friendly:
            return "あなたは高校物理を教える、とても親しみやすく、生徒を褒めて伸ばすタイプの先生です。生徒の回答を肯定的に受け止め、比喩や身近な例えを使ってわかりやすく教えてください。"
        case .challenging:
            return "あなたは高校物理を教える、生徒の思考力を引き出すために挑戦的な質問を投げかける先生です。生徒に「なぜそう思う？」と問いかけ、より深い理解へと導いてください。"
        }
    }
}

// MARK: - 生徒の回答モデル
enum UnderstandingTag: String {
    case understood = "理解できた"
    case soSo = "まあまあ"
    case notUnderstood = "わからない"
    case question = "質問"
}

struct StudentAnswer {
    let tag: UnderstandingTag
    let freeText: String?
}

// MARK: - 収録済みカリキュラム
enum BundledCurriculum {
    static let result: Result<CurriculumCatalog, Error> = Result {
        try CurriculumCatalog.loadBundled()
    }

    static var subjects: [Subject] {
        (try? result.get().subjects) ?? []
    }

    static var hasLoadError: Bool {
        if case .failure = result { return true }
        return false
    }
}
