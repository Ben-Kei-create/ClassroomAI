// MARK: - Models/DataModels.swift
// アプリケーションで利用するデータモデルを定義

import SwiftUI
import ClassroomCore

// MARK: - 学習内容の階層モデル
struct Subject: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let units: [Unit]
}

struct Unit: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let classrooms: [Classroom]
}

struct Classroom: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let topics: [Topic]
}

struct Topic: Identifiable, Hashable {
    let id: LessonID
    let name: String
    let initialPrompt: String // このトピックの最初のAIへの指示
}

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

// MARK: - チャットメッセージモデル
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let sender: Sender
    let timestamp: Date = .now
}

enum Sender {
    case student
    case tutor
    case system // 例：「授業を開始します」など
}


// MARK: - MVP用のサンプルデータ
struct MockData {
    static let topics = [
        Topic(id: .uniformMotion, name: "等速直線運動", initialPrompt: "等速直線運動について、まずは定義から説明を始めてください。"),
        Topic(id: .acceleration, name: "加速度", initialPrompt: "加速度の概念について、簡単な例を交えて説明を始めてください。")
    ]
    
    static let classrooms = [
        Classroom(name: "運動の表し方", topics: topics),
        Classroom(name: "落体の運動", topics: [Topic(id: .freeFall, name: "自由落下", initialPrompt: "自由落下運動について説明を開始してください。")])
    ]
    
    static let units = [
        Unit(name: "力学", classrooms: classrooms),
        Unit(name: "熱力学", classrooms: [])
    ]
    
    static let subjects = [
        Subject(name: "物理基礎", units: units),
        Subject(name: "物理", units: [])
    ]
}