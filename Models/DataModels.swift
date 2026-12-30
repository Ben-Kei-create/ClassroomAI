// MARK: - Models/DataModels.swift
// アプリケーションで利用するデータモデルを定義

import SwiftUI
import ClassroomCore

// MARK: - 学習内容の階層モデル
struct Subject: Identifiable, Hashable {
    let id: String
    let name: String
    let units: [Unit]
}

struct Unit: Identifiable, Hashable {
    let id: String
    let name: String
    let classrooms: [Classroom]
}

struct Classroom: Identifiable, Hashable {
    let id: String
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

// MARK: - MVP用のサンプルデータ
struct MockData {
    static let topics = [
        Topic(id: .uniformMotion, name: "等速直線運動", initialPrompt: "速度と時間から変位を求める"),
        Topic(id: .acceleration, name: "加速度", initialPrompt: "平均加速度の向きと大きさを考える")
    ]
    static let classrooms = [
        Classroom(id: "motion", name: "運動の表し方", topics: topics),
        Classroom(id: "fall", name: "落体の運動", topics: [
            Topic(id: .freeFall, name: "自由落下", initialPrompt: "自由落下の条件を考える")]),
        Classroom(id: "laws", name: "運動の法則", topics: [
            Topic(id: .newtonsFirstLaw, name: "慣性の法則", initialPrompt: "合力と速度を区別する"),
            Topic(id: .force, name: "運動方程式", initialPrompt: "合力・質量・加速度の関係を確認する"),
            Topic(id: .actionReaction, name: "作用・反作用", initialPrompt: "働く力の対象を区別する")]),
        Classroom(id: "energy", name: "仕事とエネルギー", topics: [
            Topic(id: .work, name: "仕事", initialPrompt: "力と移動方向の関係を考える"),
            Topic(id: .kineticEnergy, name: "運動エネルギー", initialPrompt: "速さによるエネルギーの変化を考える"),
            Topic(id: .conservationEnergy, name: "力学的エネルギー保存", initialPrompt: "保存の条件を確認する")])
    ]
    static let units = [
        Unit(id: "mechanics", name: "力学", classrooms: classrooms),
        Unit(id: "heat", name: "熱", classrooms: []),
        Unit(id: "waves", name: "波", classrooms: []),
        Unit(id: "electricity", name: "電気", classrooms: [])
    ]
    static let subjects = [
        Subject(id: "basic", name: "物理基礎", units: units),
        Subject(id: "physics", name: "物理", units: [])
    ]
}
