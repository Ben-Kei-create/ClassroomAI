import Foundation

/// Idealized classroom models: a single controllable relation in each domain.
public enum PhysicsLab: String, CaseIterable, Identifiable, Sendable {
    case motion, heat, wave, circuit

    public var id: String { rawValue }
    public var lesson: LessonID {
        switch self {
        case .motion: return .uniformMotion
        case .heat: return .heatCapacity
        case .wave: return .waveSpeed
        case .circuit: return .ohmsLaw
        }
    }

    public var title: String {
        switch self {
        case .motion: return "等速直線運動"
        case .heat: return "水を温める熱量"
        case .wave: return "波の速さ"
        case .circuit: return "オームの法則"
        }
    }

    public var formula: String {
        switch self {
        case .motion: return "Δx = vt"
        case .heat: return "Q = mcΔT"
        case .wave: return "v = fλ"
        case .circuit: return "I = V/R"
        }
    }

    public var condition: String {
        switch self {
        case .motion: return "速度は一定。初期位置を0 m、正向きを任意に定める。"
        case .heat: return "水の比熱4.2 J/(g·K)を一定とし、状態変化も熱損失もないとする。"
        case .wave: return "振動数と波長の関係を表す理想モデル。媒質が同じなら波の速さは一般に媒質の性質で決まるため、自由に両方を変えられるとは限らない。"
        case .circuit: return "一定抵抗の理想的なオーム抵抗。実際の回路の安全性や発熱を予測するモデルではない。"
        }
    }

    public var observation: String {
        switch self {
        case .motion: return "速度を負にするとグラフの傾きはどうなる？ 同じ時間で速度が2倍なら変位は？"
        case .heat: return "同じ温度差で水の質量を2倍にしたとき、必要な熱量はどう変わる？"
        case .wave: return "振動数を固定して波長を2倍にすると、計算上の波の速さはどうなる？"
        case .circuit: return "電圧を固定して抵抗を2倍にすると電流はどう変わる？"
        }
    }

    public var xLabel: String {
        switch self {
        case .motion: return "時間 t (s)"
        case .heat: return "温度差 ΔT (K)"
        case .wave: return "波長 λ (m)"
        case .circuit: return "電圧 V (V)"
        }
    }

    public var parameterLabel: String {
        switch self {
        case .motion: return "速度 v (m/s)"
        case .heat: return "水の質量 m (g)"
        case .wave: return "振動数 f (Hz)"
        case .circuit: return "抵抗 R (Ω)"
        }
    }

    public var yLabel: String {
        switch self {
        case .motion: return "変位 Δx (m)"
        case .heat: return "熱量 Q (J)"
        case .wave: return "速さ v (m/s)"
        case .circuit: return "電流 I (A)"
        }
    }

    public var xRange: ClosedRange<Double> {
        switch self {
        case .motion: return 0...10
        case .heat: return 0...20
        case .wave: return 0.5...5
        case .circuit: return 0...12
        }
    }

    public var parameterRange: ClosedRange<Double> {
        switch self {
        case .motion: return -5...5
        case .heat: return 50...500
        case .wave: return 1...10
        case .circuit: return 2...12
        }
    }

    /// Keep the scale fixed while parameters change so slopes remain comparable.
    public var yRange: ClosedRange<Double> {
        switch self {
        case .motion: return -50...50
        case .heat: return 0...42_000
        case .wave: return 0...50
        case .circuit: return 0...6
        }
    }

    public var xStep: Double {
        self == .wave ? 0.5 : 1
    }

    public var parameterStep: Double {
        self == .heat ? 50 : 1
    }

    public var defaultX: Double {
        switch self {
        case .motion: return 5
        case .heat: return 10
        case .wave: return 2
        case .circuit: return 6
        }
    }

    public var defaultParameter: Double {
        switch self {
        case .motion: return 2
        case .heat: return 100
        case .wave: return 3
        case .circuit: return 4
        }
    }

    /// Reject inputs outside the displayed model, including non-finite values.
    public func value(x: Double, parameter: Double) -> Double? {
        guard x.isFinite, parameter.isFinite, xRange.contains(x), parameterRange.contains(parameter) else { return nil }
        switch self {
        case .motion, .wave: return parameter * x
        case .heat: return parameter * 4.2 * x
        case .circuit: return x / parameter
        }
    }

    public struct Sample: Identifiable, Sendable {
        public let x: Double
        public let y: Double
        public var id: Double { x }
    }

    public func samples(parameter: Double) -> [Sample] {
        (0...10).compactMap { index in
            let x = index == 10 ? xRange.upperBound :
                xRange.lowerBound + (xRange.upperBound - xRange.lowerBound) * Double(index) / 10
            guard let y = value(x: x, parameter: parameter) else { return nil }
            return Sample(x: x, y: y)
        }
    }
}
