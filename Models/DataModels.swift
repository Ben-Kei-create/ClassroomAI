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
            Topic(id: .actionReaction, name: "作用・反作用", initialPrompt: "働く力の対象を区別する"),
            Topic(id: .kineticFriction, name: "動摩擦力", initialPrompt: "動摩擦係数と垂直抗力を考える"),
            Topic(id: .springForce, name: "弾性力", initialPrompt: "ばね定数と伸びの関係を考える")]),
        Classroom(id: "energy", name: "仕事とエネルギー", topics: [
            Topic(id: .work, name: "仕事", initialPrompt: "力と移動方向の関係を考える"),
            Topic(id: .kineticEnergy, name: "運動エネルギー", initialPrompt: "速さによるエネルギーの変化を考える"),
            Topic(id: .conservationEnergy, name: "力学的エネルギー保存", initialPrompt: "保存の条件を確認する")])
    ]
    static let units = [
        Unit(id: "mechanics", name: "力学", classrooms: classrooms),
        Unit(id: "heat", name: "熱", classrooms: [
            Classroom(id: "heatQuantity", name: "熱量と状態変化", topics: [
                Topic(id: .heatCapacity, name: "比熱と熱量", initialPrompt: "質量・比熱・温度差の関係を考える"),
                Topic(id: .thermalEquilibrium, name: "熱平衡", initialPrompt: "熱の移動と熱収支を考える"),
                Topic(id: .latentHeat, name: "潜熱", initialPrompt: "状態変化に必要な熱を考える"),
                Topic(id: .firstLawThermodynamics, name: "熱力学第一法則", initialPrompt: "受け取った熱と仕事から内部エネルギー変化を考える")])]),
        Unit(id: "waves", name: "波", classrooms: [
            Classroom(id: "waveBasics", name: "波の性質", topics: [
                Topic(id: .waveSpeed, name: "波の速さ", initialPrompt: "波長と振動数を考える"),
                Topic(id: .soundFrequency, name: "音の高さ", initialPrompt: "振動数と振幅を区別する"),
                Topic(id: .waveReflection, name: "固定端と自由端", initialPrompt: "反射波の変位を考える"),
                Topic(id: .wavePeriod, name: "周期と振動数", initialPrompt: "周期と振動数の逆数関係を確認する"),
                Topic(id: .waveInterference, name: "波の干渉", initialPrompt: "変位の重ね合わせを考える")])]),
        Unit(id: "electricity", name: "電気", classrooms: [
            Classroom(id: "electricCircuit", name: "電気回路", topics: [
                Topic(id: .ohmsLaw, name: "オームの法則", initialPrompt: "電圧と抵抗から電流を求める"),
                Topic(id: .seriesResistance, name: "直列回路", initialPrompt: "合成抵抗と電流を求める"),
                Topic(id: .electricPower, name: "電力と電力量", initialPrompt: "電力と電気エネルギーを区別する"),
                Topic(id: .parallelResistance, name: "並列回路", initialPrompt: "並列回路の電圧・合成抵抗を考える")])])
    ]
    static let subjects = [
        Subject(id: "basic", name: "物理基礎", units: units),
        Subject(id: "physics", name: "物理", units: [])
    ]
}
