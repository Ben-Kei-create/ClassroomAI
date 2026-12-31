import Foundation

/// Self-assessment prompts and explicit rubric criteria, not automated grading.
public struct ExplanationTask: Sendable {
    public let prompt: String
    public let criteria: [String]

    public static func task(for lesson: LessonID) -> ExplanationTask {
        switch lesson {
        case .uniformMotion:
            return .init(prompt: "速さが一定でも等速直線運動とは限らないのはなぜですか？ 例も挙げて説明しましょう。",
                         criteria: ["速度には向きもある", "等速直線運動では速さと向きが一定", "円運動など、速さ一定でも向きが変わる例を区別"])
        case .acceleration:
            return .init(prompt: "負の加速度が必ず減速を意味しない理由を説明しましょう。",
                         criteria: ["加速度は速度の変化率", "速度と加速度の符号が同じなら速さは増えることがある", "負の向きに動く例で説明"])
        case .freeFall:
            return .init(prompt: "自由落下で物体の質量が違っても加速度が同じとみなせるのはなぜですか？",
                         criteria: ["重力は質量に比例する", "運動方程式で質量が約分される", "空気抵抗を無視する条件"])
        case .force:
            return .init(prompt: "同じ物体を左右から異なる力で押すとき、加速度を決める力は何ですか？",
                         criteria: ["同じ物体に働く力を選ぶ", "向きを考えて合力を求める", "合力を質量で割る"])
        case .newtonsFirstLaw:
            return .init(prompt: "摩擦のない水平面で物体を押し、その後手を離したとき、物体はどう動きますか？",
                         criteria: ["手を離した後に水平な合力が0になる", "加速度は0", "運動中なら速度が一定のまま"])
        case .actionReaction:
            return .init(prompt: "人が壁を押すときの作用・反作用は、なぜ人に働く力のつり合いとは違うのですか？",
                         criteria: ["人が壁に及ぼす力", "壁が人に及ぼす反対向きで同じ大きさの力", "異なる物体に働く力をつり合いと区別"])
        case .work:
            return .init(prompt: "水平に歩いて荷物を持ち上げる高さを変えないとき、手の上向きの力が荷物にする仕事はなぜ0ですか？",
                         criteria: ["力は上向き、変位は水平方向", "力の移動方向成分は0", "人の体内のエネルギー消費とは別"])
        case .kineticEnergy:
            return .init(prompt: "同じ質量の物体が2倍の速さで動くと運動エネルギーはなぜ2倍ではないのですか？",
                         criteria: ["運動エネルギーはmv²/2", "速さを2倍にすると2²倍", "質量一定の条件"])
        case .conservationEnergy:
            return .init(prompt: "摩擦がある斜面で力学的エネルギーが減るとき、エネルギーは消えたのですか？",
                         criteria: ["摩擦は力学的エネルギーを減らしうる", "減少分は熱など別の形に移る", "力学的エネルギー保存と全エネルギー保存を区別"])
        case .kineticFriction:
            return .init(prompt: "水平面で下向きに追加の力を加えながら物体をすべらせると、動摩擦力はどう変化しますか？",
                         criteria: ["垂直抗力が増える", "動摩擦力の大きさは係数×垂直抗力", "動摩擦係数が同じという条件"])
        case .springForce:
            return .init(prompt: "ばねを自然長より伸ばした場合と縮めた場合で、弾性力の向きはどうなりますか？",
                         criteria: ["弾性力は自然長へ戻す向き", "伸びと縮みで向きは逆", "フックの法則の範囲で大きさは変位の絶対値に比例"])
        case .heatCapacity:
            return .init(prompt: "同じ熱量を同じ質量の水と金属に与えたとき、温度変化が異なる理由は？",
                         criteria: ["温度差はQ/(mc)", "比熱が小さい方が温度変化が大きい", "状態変化や熱損失がない条件"])
        case .thermalEquilibrium:
            return .init(prompt: "温かい水と冷たい水を混ぜたとき、平衡温度はいつ温度の単純平均になるのでしょうか？",
                         criteria: ["高温側から低温側に熱が移る", "熱容量が等しい場合", "外部や容器との熱移動を無視する条件"])
        case .latentHeat:
            return .init(prompt: "氷を加熱しているのに、融けている間は温度が上がらないのはなぜですか？",
                         criteria: ["融解に熱量が必要", "状態変化にエネルギーが使われる", "一定圧力の純物質では融解中の温度は一定"])
        case .firstLawThermodynamics:
            return .init(prompt: "気体を断熱的に圧縮すると内部エネルギーはどう変化しますか？ ΔU = Q−W の符号も説明しましょう。",
                         criteria: ["断熱なのでQ = 0", "外部が気体に仕事をするためWは負", "内部エネルギーは増える"])
        case .waveSpeed:
            return .init(prompt: "波の速さが一定なら、振動数が2倍になったとき波長はどうなりますか？",
                         criteria: ["波の速さは振動数×波長", "速さ一定なら波長と振動数は反比例", "波長は半分"])
        case .wavePeriod:
            return .init(prompt: "周期と振動数の違いを、1秒に5回振動する例で説明しましょう。",
                         criteria: ["周期は1回にかかる時間、振動数は1秒の回数", "T = 1/f", "5 Hzなら周期0.2 s"])
        case .soundFrequency:
            return .init(prompt: "高い音と大きな音の違いを、振動数と振幅で説明しましょう。",
                         criteria: ["音の高さは主に振動数", "音の大きさは振幅などに関係", "振幅を変えても振動数は必ずしも変わらない"])
        case .waveReflection:
            return .init(prompt: "ひもの固定端と自由端で、反射波の変位の向きが異なる理由を説明しましょう。",
                         criteria: ["固定端は端の変位を0に保つため反転", "自由端では変位の符号は反転しない", "進行方向の反転とは別"])
        case .waveInterference:
            return .init(prompt: "波が打ち消し合った点では、波そのものが永久に消えたと言えるでしょうか？",
                         criteria: ["同一点・同時刻の変位を足す", "等しい逆向きの変位なら合成変位0", "線形媒質では重なった波は進み続ける"])
        case .ohmsLaw:
            return .init(prompt: "抵抗が一定のとき、電圧を2倍にすると電流はどう変わり、なぜそうなるのでしょうか？",
                         criteria: ["V = RI、I = V/R", "抵抗一定なら電流は電圧に比例", "電流は2倍"])
        case .seriesResistance:
            return .init(prompt: "直列に接続した2つの抵抗で電流が共通でも、電圧降下は異なることがありますか？",
                         criteria: ["直列では電流に枝分かれがない", "各抵抗の電圧は同じ電流×各抵抗値", "抵抗値が異なれば電圧降下も異なる"])
        case .parallelResistance:
            return .init(prompt: "並列に抵抗を追加すると、なぜ合成抵抗が小さくなるのでしょうか？",
                         criteria: ["各抵抗に共通の電圧がかかる", "電流の通り道が増えて全電流が増える", "同じ電圧なら V/I で表される合成抵抗が小さくなる"])
        case .electricPower:
            return .init(prompt: "電力のWと電気エネルギーのJの違いを、一定電力で使用する場合で説明しましょう。",
                         criteria: ["電力は単位時間あたりのエネルギーで1 W = 1 J/s", "E = Pt", "時間は秒にそろえる"])
        }
    }
}

/// Records only a learner's own rubric selections during the current screen.
public struct ExplanationSelfCheck: Equatable, Sendable {
    public private(set) var revealed = false
    public private(set) var selected: Set<Int> = []
    public let criteriaCount: Int

    public init(criteriaCount: Int) { self.criteriaCount = max(0, criteriaCount) }

    public mutating func reveal() { revealed = true }

    public mutating func toggle(_ index: Int) {
        guard revealed, (0..<criteriaCount).contains(index) else { return }
        if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
    }

    public mutating func reset() {
        revealed = false
        selected.removeAll()
    }
}
