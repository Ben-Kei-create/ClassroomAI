import Foundation

public struct CheckChoice: Identifiable, Sendable {
    public let id: String
    public let text: String
    public let isCorrect: Bool
    public let feedback: String
}

public struct LessonCheck: Sendable {
    public let objective: String
    public let prerequisites: [LessonID]
    public let choices: [CheckChoice]

    private static func build(_ goal: String, _ prereq: [LessonID], _ options: [(String, Bool, String)]) -> LessonCheck {
        .init(objective: goal, prerequisites: prereq, choices: options.enumerated().map {
            .init(id: String($0.offset), text: $0.element.0, isCorrect: $0.element.1, feedback: $0.element.2)
        })
    }

    public static func check(for lesson: LessonID) -> LessonCheck {
        switch lesson {
        case .uniformMotion:
            return build("一定速度の変位と加速度を求められる", [], [
                ("+20 m、0 m/s²", true, "速度4 m/sが5秒間一定なので、変位は20 m。加速度は0です。"),
                ("+20 m、4 m/s²", false, "速度と加速度を区別しましょう。速度が変わらなければ加速度は0です。"),
                ("+9 m、0 m/s²", false, "速度と時間は足さず、変位を速度×時間で求めます。")])
        case .acceleration:
            return build("平均加速度の大きさと向きを計算できる", [.uniformMotion], [
                ("+3 m/s²", false, "速度変化は最終値−初期値。正負に注意しましょう。"),
                ("−6 m/s²", false, "−6 m/sは速度変化です。所要時間2秒で割りましょう。"),
                ("−3 m/s²", true, "(4−10)/2 = −3 m/s²です。")])
        case .freeFall:
            return build("自由落下の条件と速さを説明できる", [.acceleration], [
                ("9.8 m/s", false, "9.8は1秒間の速度変化の大きさ。2秒なら2倍です。"),
                ("19.6 m/s", true, "静止状態から v = gt = 9.8×2 = 19.6 m/s。"),
                ("39.2 m/s", false, "時間を2乗する式は落下距離の式。速度は時間に比例します。")])
        case .force:
            return build("合力と質量から加速度を求められる", [.acceleration], [
                ("4 m/s²", true, "a = F/m = 12/3 = 4 m/s²です。"),
                ("36 m/s²", false, "加速度は合力を質量で割ります。"),
                ("9 m/s²", false, "力と質量は単位が異なるため引き算できません。")])
        case .newtonsFirstLaw:
            return build("運動の有無と合力の有無を区別できる", [.uniformMotion, .acceleration], [
                ("速度と同じ向きに働く", false, "一定速度なら加速度は0です。"),
                ("0 N", true, "加速度が0なので合力は0 Nです。"),
                ("速度と反対向きに働く", false, "反対向きに合力があれば速度が変化します。")])
        case .actionReaction:
            return build("作用・反作用と力のつり合いを区別できる", [.force], [
                ("同じ物体の二箇所", false, "力の組が働く対象は異なります。"),
                ("同じ物体の重心", false, "一つの物体内の力のつり合いとは違います。"),
                ("互いに異なる二つの物体", true, "A→BとB→Aの力は異なる物体に働きます。")])
        case .work:
            return build("力の向きと移動方向 に基づく仕事を判断できる", [.force], [
                ("0 J", true, "垂直方向の力の移動方向成分は0です。"),
                ("力×移動距離", false, "同じ向きなら成立しますが、垂直な場合はcos90°を掛けます。"),
                ("移動距離に関係なく一定", false, "仕事は移動方向の力の成分と移動距離で決まります。")])
        case .kineticEnergy:
            return build("質量と速さから運動エネルギーを計算できる", [.uniformMotion, .work], [
                ("16 J", false, "mv²には1/2を掛けます。"),
                ("8 J", true, "K = 4×2²/2 = 8 Jです。"),
                ("4 J", false, "速さを2乗したうえで質量を掛け、2で割ります。")])
        case .conservationEnergy:
            return build("保存の条件と摩擦によるエネルギー移動を説明できる", [.freeFall, .work, .kineticEnergy], [
                ("常に保存される", false, "摩擦は保存力ではありません。"),
                ("増加する", false, "通常、摩擦は運動に逆らって仕事をします。"),
                ("減少し、主に熱などに変わる", true, "力学的エネルギーが減少しても、移ったエネルギーを含む全エネルギーは保存されます。")])
        }
    }
}
