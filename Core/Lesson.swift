import Foundation

public enum LessonID: String, CaseIterable, Codable, Sendable {
    case uniformMotion, acceleration, freeFall
}

public enum LessonFeedback: String, Codable, Sendable {
    case start, understood, unsure, confused, question
}

/// Bundled, deterministic teaching content. No network, AI generation or grading.
public struct PhysicsLesson: Sendable {
    public let introduction: String
    public let explanation: String
    public let example: String
    public let check: String
    public let answer: String

    public static func lesson(_ id: LessonID) -> PhysicsLesson {
        switch id {
        case .uniformMotion:
            return .init(introduction: "等速直線運動は、向きと速さが変わらない運動です。変位は速度×時間（Δx = vt）で表せます。",
                         explanation: "直線上で速度が一定なら、時間と変位は比例します。加速度は0です。速度の符号は進む向きを表します。",
                         example: "正の向きに2 m/sで3秒進むと、変位は +6 m です。反対向きの速度 −2 m/sなら変位は −6 m です。",
                         check: "確認：正の向きに4 m/sで5秒進んだときの変位と加速度は？",
                         answer: "変位は +20 m、加速度は0 m/s²です。")
        case .acceleration:
            return .init(introduction: "加速度は、単位時間あたりの速度の変化です。平均加速度は a = Δv/Δt で表します。",
                         explanation: "加速度には向きがあります。正の向きに運動していて加速度が負なら、速さが減ることがあります。単位は m/s² です。",
                         example: "速度が2 m/sから8 m/sへ3秒で変化したとき、平均加速度は (8−2)/3 = 2 m/s²です。",
                         check: "確認：速度が10 m/sから4 m/sへ2秒で変化したとき、平均加速度は？",
                         answer: "平均加速度は (4−10)/2 = −3 m/s²です。")
        case .freeFall:
            return .init(introduction: "自由落下は、空気抵抗を無視し、重力だけを受ける運動です。地表付近の重力加速度は約9.8 m/s²です。",
                         explanation: "下向きを正とし、静止状態から落下するなら v = gt、落下距離 y = gt²/2 です。空気抵抗を無視できる条件で成立します。",
                         example: "静止状態から1秒落下すると、速さは約9.8 m/s、落下距離は約4.9 m です。",
                         check: "確認：静止状態から2秒自由落下したときの速さは？（g = 9.8 m/s²）",
                         answer: "速さは 9.8 × 2 = 19.6 m/s です。")
        }
    }

    public func response(to feedback: LessonFeedback, freeText: String) -> String {
        switch feedback {
        case .start: return introduction + "\n\n" + example
        case .understood: return check + "\n\n「解答を確認」で答えを確認できます。"
        case .unsure, .confused: return explanation + "\n\n" + example
        case .question:
            // Arbitrary text is not interpreted. Do not pretend to answer it.
            return "オフライン教材は自由記述の質問を解析できません。関連する基礎説明を再表示します。\n\n" + explanation
        }
    }
}
