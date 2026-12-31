import Foundation

public enum ReferenceDomain: String, CaseIterable, Identifiable, Sendable {
    case mechanics = "力学"
    case heat = "熱"
    case waves = "波"
    case electricity = "電気"
    public var id: String { rawValue }
}

/// A recall card with notation, use conditions and a specific misconception to avoid.
public struct FormulaCard: Identifiable, Sendable {
    public let lesson: LessonID
    public let domain: ReferenceDomain
    public let title: String
    public let recall: String
    public let relationship: String
    public let symbols: String
    public let condition: String
    public let caution: String
    public var id: LessonID { lesson }

    private static func card(_ lesson: LessonID, _ domain: ReferenceDomain, _ title: String, _ recall: String,
                             _ relationship: String, _ symbols: String, _ condition: String, _ caution: String) -> FormulaCard {
        .init(lesson: lesson, domain: domain, title: title, recall: recall, relationship: relationship,
              symbols: symbols, condition: condition, caution: caution)
    }

    public static let all: [FormulaCard] = [
        card(.uniformMotion, .mechanics, "等速直線運動", "時間と速度から変位をどう求める？", "Δx = vt",
             "Δx：変位(m)、v：速度(m/s)、t：経過時間(s)", "直線上の速度が一定。", "変位には符号がある。移動距離は非負。"),
        card(.acceleration, .mechanics, "平均加速度", "速度が変わったとき、平均加速度をどう計算する？", "a = (v − v₀)/Δt",
             "a：平均加速度(m/s²)、v・v₀：終・初速度(m/s)、Δt：時間差(s)", "Δt > 0。直線上の符号付き速度で考える。", "負の加速度は常に減速を意味しない。"),
        card(.freeFall, .mechanics, "自由落下", "静かに落とした物体の速さ・距離はどう変わる？", "v = gt、y = gt²/2",
             "g：約9.8 m/s²、t：経過時間(s)、v：速さ(m/s)、y：落下距離(m)", "初速度0。地表近く、空気抵抗なし。", "時間2倍なら速さ2倍・距離4倍。"),
        card(.force, .mechanics, "運動方程式", "合力・質量・加速度の関係は？", "ΣF = ma",
             "ΣF：合力(N)、m：質量(kg)、a：加速度(m/s²)", "慣性系、質量一定で適用する。", "一つの力だけではなく、同じ物体の力を向きも含めて合計する。"),
        card(.newtonsFirstLaw, .mechanics, "慣性の法則", "合力が0の物体はどう運動する？", "ΣF = 0 → 速度一定",
             "ΣF：物体にはたらく合力(N)、速度は向きを含む量。", "慣性系で成立する。", "静止だけでなく等速直線運動も含む。"),
        card(.actionReaction, .mechanics, "作用・反作用", "物体AがBに力を加えたとき、BからAへの力は？", "F(A→B) = −F(B→A)",
             "F：互いに及ぼす力(N)。矢印は作用する側から受ける側。", "同じ相互作用の一対の力。", "作用・反作用は異なる物体に働くので、同じ物体上のつり合いとは別。"),
        card(.kineticFriction, .mechanics, "動摩擦力", "動摩擦係数と垂直抗力から摩擦力の大きさをどう求める？", "f = μN",
             "f：動摩擦力の大きさ(N)、μ：動摩擦係数(無次元)、N：垂直抗力(N)", "接触面が相対的にすべっているときの近似モデル。", "静止摩擦力を常にμNとみなさない。"),
        card(.springForce, .mechanics, "弾性力", "ばねの変位と弾性力の関係は？", "F = −kx（符号付き）",
             "F：弾性力(N)、k：ばね定数(N/m)、x：自然長からの変位(m)", "フックの法則が成立する範囲。", "伸びのcmはmに直す。力は自然長へ戻す向き。"),
        card(.work, .mechanics, "仕事", "力と移動方向が異なる場合、仕事をどう求める？", "W = Fs cosθ",
             "W：仕事(J)、F：一定の力の大きさ(N)、s：移動距離(m)、θ：力と移動の角", "一定の力と直線変位。", "垂直な力の仕事は0、逆向きの力は負の仕事。"),
        card(.kineticEnergy, .mechanics, "運動エネルギー", "速さを2倍にすると運動エネルギーは何倍？", "K = mv²/2",
             "K：運動エネルギー(J)、m：質量(kg)、v：速さ(m/s)", "古典力学の速さの範囲。", "質量一定で速さ2倍なら4倍。"),
        card(.conservationEnergy, .mechanics, "力学的エネルギー保存", "どの条件で運動・位置エネルギーの和が一定？", "K + U = 一定、U = mgh（重力）",
             "K・U：エネルギー(J)、m：質量(kg)、g：重力加速度(m/s²)、h：基準からの高さ(m)", "保存力のみが仕事をする。U = mghは地表近く。", "摩擦で力学的エネルギーは減っても、熱等を含めるとエネルギーが消えたわけではない。"),
        card(.heatCapacity, .heat, "比熱と熱量", "水を温める熱量は質量と温度差にどう関係する？", "Q = mcΔT",
             "Q：熱量(J)、m：質量(g)、c：比熱(J/(g·K))、ΔT：温度差(K)", "比熱がほぼ一定で状態変化なし。", "質量と比熱の単位をそろえる。温度差の1 ℃は1 Kに相当。"),
        card(.thermalEquilibrium, .heat, "熱平衡", "高温側の失う熱と低温側の受け取る熱の関係は？", "Q失 = Q得",
             "熱量はJ。各物体ではQ = mcΔT（熱量の大きさ）。", "外部との熱移動なし。容器も含めた熱収支を考える。", "温度の単純平均は熱容量が同じ場合に限る。"),
        card(.latentHeat, .heat, "潜熱", "温度が変わらない状態変化の熱量は？", "Q = mL",
             "Q：熱量(J)、m：質量(g)、L：単位質量あたりの潜熱(J/g)", "一定圧力、純物質の状態変化。", "温度変化がなくても熱量は0と限らない。"),
        card(.firstLawThermodynamics, .heat, "熱力学第一法則", "受け取った熱と外部へした仕事から内部エネルギー変化は？", "ΔU = Q − W",
             "ΔU：内部エネルギー変化(J)、Q：系に入る熱(J)、W：系が外へした仕事(J)", "熱と仕事でエネルギーが移る閉じた系。符号の約束を固定。", "系が外部から仕事を受けるとWは負。"),
        card(.wavePeriod, .waves, "周期と振動数", "周期は振動数にどう依存する？", "T = 1/f",
             "T：周期(s)、f：振動数(Hz)", "周期的な振動、f > 0。", "波長は距離、周期は時間。"),
        card(.waveSpeed, .waves, "波の速さ", "波長と振動数から波の速さは？", "v = fλ",
             "v：波の速さ(m/s)、f：振動数(Hz)、λ：波長(m)", "周期的な進行波。媒質条件による。", "波の速さと媒質粒子の振動速度は別。"),
        card(.soundFrequency, .waves, "音の高さ", "音の高さと大きさは主に何に関係する？", "高さ：主に振動数／大きさ：主に振幅",
             "振動数：Hz。振幅は振動の大きさ（変位や音圧などの量）。", "他の条件を固定した単純な音の比較。", "振幅を変えても振動数は必ずしも変わらない。"),
        card(.waveReflection, .waves, "波の反射", "固定端と自由端の変位はどう違う？", "固定端：反転、自由端：反転なし",
             "変位：基準位置からの向き付き変化(m)。", "理想的なひもの端での反射。", "波の進行方向の反転と変位の反転は別。"),
        card(.waveInterference, .waves, "波の干渉", "重なった2つの波の変位は？", "y = y₁ + y₂",
             "y・y₁・y₂：同じ点・同じ時刻での符号付き変位(m)", "線形な波の重ね合わせ。", "打ち消し合いは波の消滅を意味しない。"),
        card(.ohmsLaw, .electricity, "オームの法則", "抵抗と電圧・電流の関係は？", "V = RI",
             "V：電圧(V)、R：抵抗(Ω)、I：電流(A)", "温度一定など、オームの法則に従う抵抗。", "抵抗の両端電圧を使う。"),
        card(.seriesResistance, .electricity, "直列回路", "2つの抵抗を直列につなぐと合成抵抗は？", "R = R₁ + R₂",
             "R・R₁・R₂：抵抗(Ω)、電流は共通。", "枝分かれのない直列接続。", "各抵抗の両端電圧は必ずしも同じではない。"),
        card(.parallelResistance, .electricity, "並列回路", "2つの抵抗を並列につなぐと合成抵抗は？", "1/R = 1/R₁ + 1/R₂",
             "R・R₁・R₂：抵抗(Ω)、両端の電圧は共通。", "同一の2点に接続した正の抵抗。", "逆数の和を取った後、さらにその逆数を求める。"),
        card(.electricPower, .electricity, "電力と電気エネルギー", "一定電力で時間tだけ使う電気エネルギーは？", "P = VI、E = Pt",
             "P：電力(W)、V：電圧(V)、I：電流(A)、E：エネルギー(J)、t：時間(s)", "直流で、E = Ptは電力一定。", "1 W = 1 J/s。時間の分・時・秒を混同しない。")
    ]

    public static func search(_ query: String) -> [FormulaCard] {
        let words = query.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard !words.isEmpty else { return all }
        return all.filter { card in
            let haystack = [card.domain.rawValue, card.title, card.recall, card.relationship, card.symbols, card.condition, card.caution].joined(separator: " ")
            return words.allSatisfy { haystack.range(of: $0, options: [.caseInsensitive, .widthInsensitive]) != nil }
        }
    }
}
