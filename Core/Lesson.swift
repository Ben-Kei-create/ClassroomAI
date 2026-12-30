import Foundation

public enum LessonID: String, CaseIterable, Codable, Sendable {
    case uniformMotion, acceleration, freeFall
    case force, newtonsFirstLaw, actionReaction, work, kineticEnergy, conservationEnergy
}

public enum LessonFeedback: String, Codable, Sendable {
    case start, understood, unsure, confused, question
}

/// Bundled, deterministic teaching content. No network or AI generation.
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
        case .force:
            return .init(introduction: "質量・加速度・合力の関係を調べます。F = ma（単位 N）です。",
                         explanation: "加速度の向きは合力の向きと一致します。個々の力でなく、物体に作用する力の合計を使います。",
                         example: "質量2 kgの物体の合力が6 Nなら、加速度は3 m/s²です。",
                         check: "確認：質量3 kg、合力12 Nの物体の加速度は？",
                         answer: "12 ÷ 3 = 4 m/s²です。")
        case .newtonsFirstLaw:
            return .init(introduction: "慣性の法則：合力が0なら、静止した物体は静止し続け、運動中の物体は等速直線運動を続けます。",
                         explanation: "一定速度で動くために合力が必要なのではありません。力がつり合っていると加速度は0です。",
                         example: "摩擦のない水平面上で、力を受けない物体は速さと向きを保ちます。",
                         check: "確認：等速直線運動中の物体に働く合力は？",
                         answer: "0 Nです。速度が0とは限りません。")
        case .actionReaction:
            return .init(introduction: "作用・反作用の法則：物体AがBに力を及ぼすと、BもAに同じ大きさで反対向きの力を及ぼします。",
                         explanation: "作用・反作用の力は異なる物体に働きます。一つの物体上で相殺する力のつり合いとは区別します。",
                         example: "人が壁を20 Nで押すと、壁も人を反対向きに20 Nで押します。",
                         check: "確認：作用・反作用の力の組はどの物体に働きますか？",
                         answer: "互いに異なる二つの物体に働きます。")
        case .work:
            return .init(introduction: "一定の力が移動方向と角度θをなすとき、仕事は W = Fs cosθ です。単位は J（ジュール）です。",
                         explanation: "仕事は移動方向の力の成分に移動距離を掛けます。垂直な力は仕事をしません。",
                         example: "進行方向に5 Nの力で3 m押すと、仕事は15 Jです。",
                         check: "確認：移動と垂直な力がする仕事は？",
                         answer: "0 Jです。cos90° = 0 です。")
        case .kineticEnergy:
            return .init(introduction: "運動エネルギーは K = mv²/2 です。質量と速さから求めるスカラー量です。",
                         explanation: "質量が変わらなければ運動エネルギーは速さの2乗に比例します。速さを2倍にすると4倍です。",
                         example: "質量2 kg、速さ3 m/sなら運動エネルギーは9 Jです。",
                         check: "確認：質量4 kg、速さ2 m/sの物体の運動エネルギーは？",
                         answer: "4 × 2² ÷ 2 = 8 Jです。")
        case .conservationEnergy:
            return .init(introduction: "重力など保存力だけが仕事をする場合、運動エネルギーと位置エネルギーの和が保存されます。",
                         explanation: "重力による位置エネルギーは基準面と高さの差に対し U = mgh です。摩擦が働く場合、力学的エネルギーは一般に保存されません。",
                         example: "空気抵抗を無視し高さ2 mから静止落下する場合、位置エネルギーの減少分が運動エネルギーになります。",
                         check: "確認：摩擦のある斜面を物体が滑るとき、力学的エネルギーは一般にどうなりますか？",
                         answer: "減少します。減った分は主に熱などへ移ります。")
        }
    }

    public func response(to feedback: LessonFeedback, freeText: String) -> String {
        switch feedback {
        case .start: return introduction + "\n\n" + example
        case .understood: return check + "\n\n下の選択肢から考えてみましょう。"
        case .unsure, .confused: return explanation + "\n\n" + example
        case .question:
            // Arbitrary text is not interpreted. Do not pretend to answer it.
            return "オフライン教材は自由記述の質問を解析できません。関連する基礎説明を再表示します。\n\n" + explanation
        }
    }
}
