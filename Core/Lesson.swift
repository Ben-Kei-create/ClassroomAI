import Foundation

public enum LessonID: String, CaseIterable, Codable, Sendable {
    case uniformMotion, acceleration, freeFall
    case force, newtonsFirstLaw, actionReaction, work, kineticEnergy, conservationEnergy
    case heatCapacity, thermalEquilibrium, latentHeat
    case waveSpeed, soundFrequency, waveReflection
    case ohmsLaw, seriesResistance, electricPower
    case kineticFriction, springForce, firstLawThermodynamics, wavePeriod, waveInterference, parallelResistance
}

public enum LessonFeedback: String, Codable, Sendable {
    case start, understood, unsure, confused, question
}

/// Bundled, deterministic teaching content. No network or AI generation.
public struct PhysicsLesson: Codable, Hashable, Sendable {
    public let introduction: String
    public let explanation: String
    public let example: String
    public let check: String
    public let answer: String

    public static func lesson(_ id: LessonID) -> PhysicsLesson {
        if let content = try? CurriculumCatalog.bundledResult.get().topic(id)?.content {
            return content
        }
        // Fail closed rather than returning fabricated lesson material.
        let unavailable = "収録教材を読み込めません。"
        return .init(introduction: unavailable, explanation: unavailable,
                     example: "", check: unavailable, answer: unavailable)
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
