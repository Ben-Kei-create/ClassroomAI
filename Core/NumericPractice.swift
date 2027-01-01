import Foundation

public enum NumericResult: Equatable, Sendable {
    case invalid, incorrect, wrongUnit, correct
}

/// A second calculation task with an explicit, canonical unit and supported alternatives.
public struct NumericPractice: Sendable {
    public let prompt: String
    public let unit: String
    public let expected: Double
    public let tolerance: Double
    public let hint: String
    public let explanation: String

    /// Supported units are deliberately bounded to each question and its physical dimension.
    private var conversions: [(symbol: String, factor: Double, offset: Double)] {
        let base = (symbol: unit, factor: 1.0, offset: 0.0)
        switch unit {
        case "m": return [base, ("cm", 0.01, 0)]
        case "m/s": return [base, ("km/h", 1.0 / 3.6, 0)]
        case "m/s²": return [base, ("cm/s²", 0.01, 0)]
        case "J": return [base, ("kJ", 1000, 0)]
        case "℃": return [base, ("K", 1, -273.15)]
        case "Hz": return [base, ("kHz", 1000, 0)]
        case "V": return [base, ("mV", 0.001, 0)]
        case "N": return [base, ("kN", 1000, 0)]
        case "s": return [base, ("ms", 0.001, 0)]
        case "Ω": return [base, ("kΩ", 1000, 0)]
        default: return [base]
        }
    }

    /// Two plausible incompatible units are included so the learner must check dimension.
    public var unitOptions: [String] {
        let alternatives = conversions.map { $0.symbol }
        let distractors = ["m", "s", "Hz", "J", "N", "W", "V", "A", "Ω"].filter { !alternatives.contains($0) }
        return (alternatives + Array(distractors.prefix(2))).sorted()
    }

    public func evaluate(_ input: String) -> NumericResult {
        evaluate(input, submittedUnit: unit)
    }

    public func evaluate(_ input: String, submittedUnit: String) -> NumericResult {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = trimmed.applyingTransform(.fullwidthToHalfwidth, reverse: false)?
            .replacingOccurrences(of: "−", with: "-") ?? trimmed
        guard normalized.utf8.count <= 32,
              normalized.range(of: #"^[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$"#, options: .regularExpression) != nil,
              let number = Double(normalized), number.isFinite else { return .invalid }
        guard !submittedUnit.isEmpty else { return .invalid }
        guard let conversion = conversions.first(where: { $0.symbol == submittedUnit }) else { return .wrongUnit }
        let canonical = number * conversion.factor + conversion.offset
        guard canonical.isFinite else { return .invalid }
        return abs(canonical - expected) <= tolerance ? .correct : .incorrect
    }

    private static func build(_ prompt: String, _ unit: String, _ expected: Double, _ tolerance: Double = 0.001, _ hint: String, _ explanation: String) -> NumericPractice {
        .init(prompt: prompt, unit: unit, expected: expected, tolerance: tolerance, hint: hint, explanation: explanation)
    }

    public static func exercise(for lesson: LessonID) -> NumericPractice? {
        switch lesson {
        case .uniformMotion:
            return build("負の向きへ3 m/sの一定の速さで4秒進むと、変位はいくらですか？", "m", -12,
                         0.001, "速度は負の値です。変位 = 速度×時間。", "−3×4 = −12 m。距離12 mと変位−12 mは区別します。")
        case .acceleration:
            return build("正の向きの速度が12 m/sから3 m/sまで3秒で変わりました。平均加速度は？", "m/s²", -3,
                         0.001, "最終速度から初速度を引き、時間で割ります。", "(3−12)/3 = −3 m/s²。")
        case .freeFall:
            return build("静止状態から1.5秒間自由落下したときの速さは？ g = 9.8 m/s²、空気抵抗なし。", "m/s", 14.7,
                         0.01, "静止状態からなので v = gt。", "9.8×1.5 = 14.7 m/s。")
        case .force:
            return build("質量5 kgの台車に正の向きに20 N、負の向きに5 Nの力が働くときの加速度は？", "m/s²", 3,
                         0.001, "まず力を符号付きで足し、合力を質量で割ります。", "合力は20−5 = 15 N。15/5 = 3 m/s²。")
        case .work:
            return build("進行方向と反対向きに4 Nの摩擦力が働き、物体が3 m移動しました。摩擦力の仕事は？", "J", -12,
                         0.001, "力と移動方向の角度は180°。cos180° = −1です。", "W = 4×3×(−1) = −12 J。")
        case .kineticEnergy:
            return build("質量3 kg、速さ4 m/sの物体の運動エネルギーは？", "J", 24,
                         0.001, "速さを2乗して質量を掛け、2で割ります。", "K = 3×4²/2 = 24 J。")
        case .conservationEnergy:
            return build("質量2 kgの物体を高さ5 mから静かに落としました。床直前の運動エネルギーは？ g = 9.8 m/s²、空気抵抗なし。", "J", 98,
                         0.01, "基準を床に取ると、最初の位置エネルギーが運動エネルギーになります。", "K = mgh = 2×9.8×5 = 98 J。")
        case .heatCapacity:
            return build("水150 g（比熱4.2 J/(g·K)）を8 K温めるための熱量は？", "J", 5040,
                         0.1, "熱量 = 質量×比熱×温度差。", "150×4.2×8 = 5040 J。")
        case .thermalEquilibrium:
            return build("70 ℃の水100 gと30 ℃の水300 gを混ぜます。外部や容器への熱移動なしとして、平衡温度は？", "℃", 40,
                         0.01, "100(70−T) = 300(T−30) を解きます。", "7000−100T = 300T−9000 より T = 40 ℃。")
        case .latentHeat:
            return build("0 ℃の氷15 gを0 ℃の水にするための熱量は？ 融解熱334 J/g。", "J", 5010,
                         0.1, "温度差ではなく融解熱を使います。", "15×334 = 5010 J。")
        case .waveSpeed:
            return build("波の速さ15 m/s、波長0.5 mのとき振動数は？", "Hz", 30,
                         0.01, "v = fλ を f について解きます。", "f = 15/0.5 = 30 Hz。")
        case .ohmsLaw:
            return build("8 Ωの抵抗に0.75 Aの電流を流したとき、両端の電圧は？", "V", 6,
                         0.001, "V = RI です。", "8×0.75 = 6 V。")
        case .seriesResistance:
            return build("2 Ωと6 Ωを直列につなぎ16 Vを加えました。6 Ωの抵抗の両端の電圧は？", "V", 12,
                         0.001, "合成抵抗から回路の電流を求め、その電流と6 Ωから電圧を求めます。", "R = 8 Ω、I = 16/8 = 2 A。6×2 = 12 V。")
        case .electricPower:
            return build("10 V、0.3 Aの機器を1分間使うと受け取る電気エネルギーはいくらですか？", "J", 180,
                         0.01, "1分は60秒。電力×秒数で熱量や仕事と同じJになります。", "P = 10×0.3 = 3 W、E = 3×60 = 180 J。")
        case .kineticFriction:
            return build("垂直抗力50 N、動摩擦係数0.12のすべる物体の動摩擦力の大きさは？", "N", 6,
                         0.001, "動摩擦係数×垂直抗力です。", "0.12×50 = 6 N。")
        case .springForce:
            return build("ばね定数150 N/mのばねを自然長から4 cm伸ばしました。弾性力の大きさは？", "N", 6,
                         0.001, "伸びをmで表してばね定数を掛けます。", "150×0.04 = 6 N。")
        case .firstLawThermodynamics:
            return build("気体が70 Jの熱を受け取り、外部から気体に30 Jの仕事をしました。内部エネルギーの変化は？", "J", 100,
                         0.001, "気体がした仕事は−30 Jです。ΔU = Q−W。", "70−(−30) = 100 J。")
        case .wavePeriod:
            return build("振動数2.5 Hzの波の周期は？", "s", 0.4,
                         0.001, "T = 1/f。", "1/2.5 = 0.4 s。")
        case .parallelResistance:
            return build("6 Ωと12 Ωの抵抗を並列でつないだとき、合成抵抗は？", "Ω", 4,
                         0.001, "それぞれの抵抗の逆数を足し、その逆数を取ります。", "1/R=1/6+1/12=1/4 より4 Ω。")
        case .newtonsFirstLaw, .actionReaction, .soundFrequency, .waveReflection, .waveInterference:
            return nil
        }
    }
}
