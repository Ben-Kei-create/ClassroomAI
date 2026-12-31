import Foundation

/// Independent concept questions, different from the saved lesson checks.
public struct ConceptQuestion: Identifiable, Sendable {
    public let id: String
    public let lesson: LessonID
    public let prompt: String
    public let choices: [CheckChoice]

    private static func make(_ lesson: LessonID, _ prompt: String, _ options: [(String, Bool, String)]) -> ConceptQuestion {
        .init(id: lesson.rawValue + "-concept-v1", lesson: lesson, prompt: prompt, choices: options.enumerated().map {
            .init(id: String($0.offset), text: $0.element.0, isCorrect: $0.element.1, feedback: $0.element.2)
        })
    }

    public static let bank: [ConceptQuestion] = [
        make(.acceleration, "正の向きに動く車の速度が減少しています。加速度の向きは？", [
            ("正の向き", false, "速度の向きと速度の変化の向きは別です。"),
            ("負の向き", true, "正の速度が減るので速度変化は負、加速度も負です。"),
            ("加速度は0", false, "速度が変化しているので加速度は0ではありません。")]),
        make(.newtonsFirstLaw, "机の上の本が静止しています。重力が働いているのに加速しない理由は？", [
            ("重力と机からの垂直抗力がつり合う", true, "両方が本に働き、合力が0になります。"),
            ("静止中は重力が消える", false, "静止中も重力は働いています。"),
            ("机が本の重力を反作用として打ち消す", false, "重力の反作用は本が地球を引く力です。")]),
        make(.actionReaction, "歩くとき、足が地面を後方へ押します。人を前方へ進める力は？", [
            ("足が地面を押す力", false, "その力は地面に働きます。"),
            ("地球の重力", false, "水平に進むための力は摩擦によります。"),
            ("地面が足を前方へ押す静止摩擦力", true, "作用・反作用の組のうち、人に作用する力を考えます。")]),
        make(.heatCapacity, "同じ質量の水と金属に同じ熱量を与えます。比熱の小さい方は？（状態変化なし）", [
            ("温度変化が大きい", true, "ΔT = Q/(mc) なので比熱が小さいと温度差が大きくなります。"),
            ("温度変化が小さい", false, "比熱が小さいほど同じ温度変化に必要な熱量は少なくなります。"),
            ("温度変化は必ず同じ", false, "質量と熱量が同じでも比熱で温度変化は異なります。")]),
        make(.thermalEquilibrium, "20 ℃の水と60 ℃の水を混ぜ、熱の出入りを無視すると50 ℃になりました。どちらの水が多かった？", [
            ("20 ℃の水", false, "低温側の質量が多ければ平衡温度は20 ℃に近づきます。"),
            ("同じ質量", false, "同じ質量なら40 ℃になります。"),
            ("60 ℃の水", true, "同じ比熱なら平衡温度は質量の多い側の温度に近づきます。")]),
        make(.latentHeat, "氷と水が共存し、一定圧力で氷が融け続けています。加えた熱は主に何に使われますか？", [
            ("水の温度だけを急上昇させる", false, "融解中の純物質は融点に保たれます。"),
            ("固体から液体への状態変化", true, "融解熱が必要で、状態変化中は温度がほぼ一定です。"),
            ("熱は物体に入らない", false, "温度が一定でも熱は物体に入ります。")]),
        make(.waveSpeed, "同じ媒質を同じ速さで進む波で、振動数を2倍にすると波長は？", [
            ("2倍", false, "速さが一定なら振動数と波長は反比例します。"),
            ("変わらない", false, "v = fλ なので振動数を変えると波長も変わります。"),
            ("半分", true, "λ = v/f。振動数が2倍で波長は1/2です。")]),
        make(.soundFrequency, "同じ振動数の音で、振幅だけを大きくしました。主に変わるのは？", [
            ("音の高さ", false, "高さは主に振動数に関係します。"),
            ("音の大きさ", true, "同じ条件なら大きな振幅は音圧の大きさと関係します。"),
            ("振動数", false, "振幅の変化は振動回数とは別です。")]),
        make(.waveReflection, "ひもの上向きの山が自由端に達しました。理想的な自由端で反射した山の向きは？", [
            ("上向きのまま", true, "自由端では反射波の変位は反転しません。"),
            ("下向き", false, "変位が反転するのは固定端の反射です。"),
            ("必ず消滅する", false, "理想的な自由端では反射波が生じます。")]),
        make(.ohmsLaw, "一定抵抗の両端電圧を半分にすると、電流はどうなりますか？", [
            ("2倍になる", false, "一定抵抗で電流は電圧に比例します。"),
            ("変わらない", false, "抵抗が一定でも、電圧が変われば電流が変わります。"),
            ("半分になる", true, "I = V/R なのでVが半分ならIも半分です。")]),
        make(.seriesResistance, "直列回路の2 Ωと6 Ωの抵抗。どちらの抵抗により大きな電圧がかかりますか？", [
            ("2 Ω", false, "同じ電流が流れるので抵抗が大きいほど電圧降下も大きいです。"),
            ("6 Ω", true, "V = RI でIは共通なので、6 Ωの電圧は2 Ωの3倍です。"),
            ("同じ", false, "直列回路で共通なのは電流です。")]),
        make(.electricPower, "同じ電力の機器を2倍の時間使うと、消費する電気エネルギーは？", [
            ("2倍", true, "E = Pt なので電力一定で時間2倍ならエネルギーも2倍です。"),
            ("半分", false, "使用時間が増えると消費するエネルギーは増えます。"),
            ("変わらない", false, "電力と電気エネルギーは別の量です。")])
    ]
}

/// A quiz run, no claims about stored mastery. Only first responses count.
public struct ConceptQuizRun: Sendable {
    public let id = UUID()
    public let questions: [ConceptQuestion]
    public private(set) var answers: [String: String] = [:]
    public private(set) var index = 0

    public init(questions: [ConceptQuestion] = ConceptQuestion.bank) {
        self.questions = questions
    }

    public var current: ConceptQuestion? {
        questions.indices.contains(index) ? questions[index] : nil
    }
    public var currentAnswer: CheckChoice? {
        guard let current, let answer = answers[current.id] else { return nil }
        return current.choices.first { $0.id == answer }
    }
    public var completed: Bool { index >= questions.count }
    public var correctCount: Int {
        questions.filter { question in
            question.choices.contains { $0.id == answers[question.id] && $0.isCorrect }
        }.count
    }
    public var missedLessons: [LessonID] {
        questions.filter { question in
            guard let id = answers[question.id] else { return false }
            return question.choices.contains { $0.id == id && !$0.isCorrect }
        }.map(\.lesson)
    }

    @discardableResult
    public mutating func answer(_ id: String) -> Bool {
        guard let current, answers[current.id] == nil,
              current.choices.contains(where: { $0.id == id }) else { return false }
        answers[current.id] = id
        return true
    }

    @discardableResult
    public mutating func advance() -> Bool {
        guard currentAnswer != nil else { return false }
        index += 1
        return true
    }
}
