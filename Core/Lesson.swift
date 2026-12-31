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
        case .heatCapacity:
            return .init(introduction: "物体の温度変化に必要な熱量は Q = mcΔT で表せます。c は比熱です。",
                         explanation: "質量mと比熱cが大きいほど、同じ温度だけ上げるための熱量が大きくなります。状態変化がなく比熱がほぼ一定の範囲で使います。",
                         example: "水100 g（比熱4.2 J/(g·K)）を10 K温めるには、100×4.2×10 = 4200 Jが必要です。",
                         check: "水200 g（比熱4.2 J/(g·K)）を5 K温めるのに必要な熱量は？",
                         answer: "200×4.2×5 = 4200 Jです。")
        case .thermalEquilibrium:
            return .init(introduction: "温度の異なる物体を熱的に接触させると、高温側から低温側へ熱が移動します。",
                         explanation: "外部への熱の出入りを無視できれば、高温側の失った熱量と低温側の得た熱量は等しくなります。熱平衡では温度が等しくなります。",
                         example: "熱の出入りや容器の熱容量を無視して、60 ℃と20 ℃の同じ質量の水を混ぜると40 ℃になります。",
                         check: "同じ条件で80 ℃の水100 gと20 ℃の水200 gを混ぜると何℃になりますか？",
                         answer: "100(80−T)=200(T−20)より40 ℃です。")
        case .latentHeat:
            return .init(introduction: "状態変化に必要な熱量は Q = mL で表せます。Lは単位質量あたりの潜熱です。",
                         explanation: "一定圧力で純物質が融解している間、受け取る熱は状態変化に使われ、温度は一定です。",
                         example: "0 ℃の氷10 gを0 ℃の水にするには、融解熱を334 J/gとすると3340 Jが必要です。",
                         check: "0 ℃の氷20 gを完全に融かし0 ℃の水にするための熱量は？（L = 334 J/g）",
                         answer: "20×334 = 6680 Jです。")
        case .waveSpeed:
            return .init(introduction: "波の速さv、振動数f、波長λの関係は v = fλ です。",
                         explanation: "1秒間にf回振動し、1周期の間に波が波長λだけ進むので、波の速さは積になります。媒質の粒子が波の速さで移動するとは限りません。",
                         example: "振動数5 Hz、波長2 mの波は10 m/sで進みます。",
                         check: "速さ12 m/s、振動数4 Hzの波の波長は？",
                         answer: "λ = v/f = 12/4 = 3 mです。")
        case .soundFrequency:
            return .init(introduction: "音の高さは主に振動数で決まり、振動数が大きいほど高い音になります。",
                         explanation: "振動数は1秒あたりの振動回数で、単位はHzです。振幅は音の大きさに関係します。振動数と振幅を区別しましょう。",
                         example: "440 Hzの音と880 Hzの音を比べると、後者は振動数が2倍で1オクターブ高くなります。",
                         check: "同じ振幅で振動数だけが2倍になると、音の高さはどう変わりますか？",
                         answer: "1オクターブ高くなります。")
        case .waveReflection:
            return .init(introduction: "波は境界で反射することがあります。固定端反射では変位の符号が反転します。",
                         explanation: "固定端では端の変位が常に0になるため、反射波は入射波と逆向きの変位になります。自由端では変位の符号は反転しません。",
                         example: "張ったひもの上向きの山が固定端に達すると、下向きの谷となって戻ります。",
                         check: "ひもの下向きの谷が固定端で反射すると、どのような形で戻りますか？",
                         answer: "上向きの山です。固定端で変位が反転します。")
        case .ohmsLaw:
            return .init(introduction: "抵抗の両端の電圧V、流れる電流I、抵抗Rの関係は V = RI です。",
                         explanation: "温度などが一定でオームの法則に従う抵抗では、電流は電圧に比例します。電圧はV、電流はA、抵抗はΩで表します。",
                         example: "6 Ωの抵抗に12 Vを加えると、電流は12/6 = 2 Aです。",
                         check: "4 Ωの抵抗の両端に6 Vを加えたときの電流は？",
                         answer: "I = V/R = 6/4 = 1.5 Aです。")
        case .seriesResistance:
            return .init(introduction: "抵抗を直列につなぐと、合成抵抗は R = R₁ + R₂ となります。",
                         explanation: "直列回路では各抵抗を同じ電流が流れ、電源電圧は各抵抗の電圧降下の和になります。",
                         example: "2 Ωと4 Ωの抵抗を直列にし6 Vを加えると、合成抵抗6 Ω、電流1 Aになります。",
                         check: "3 Ωと6 Ωの抵抗を直列につなぎ18 Vを加えたときの電流は？",
                         answer: "合成抵抗9 Ωなので18/9 = 2 Aです。")
        case .electricPower:
            return .init(introduction: "電力は単位時間に移る電気エネルギーで、P = VI と表せます。",
                         explanation: "電力の単位はW（J/s）です。一定電力Pで時間tだけ使うと電気エネルギーは E = Pt となります。",
                         example: "6 Vで2 Aの機器は12 Wです。10秒間で120 Jの電気エネルギーを受け取ります。",
                         check: "12 V、0.5 Aの機器を20秒使うと受け取る電気エネルギーは？",
                         answer: "P = 12×0.5 = 6 W、E = 6×20 = 120 Jです。")
        case .kineticFriction:
            return .init(introduction: "すべっている物体には動摩擦力がはたらきます。大きさは f = μN と表せます（μは動摩擦係数、Nは垂直抗力）。",
                         explanation: "摩擦力の向きは接触面での相対運動に逆らう向きです。水平面でも他の鉛直方向の力がある場合、垂直抗力は重力と等しいとは限りません。静止摩擦力は必要に応じて変化し、動摩擦力と区別します。",
                         example: "垂直抗力が20 N、動摩擦係数0.30なら動摩擦力の大きさは0.30×20 = 6 Nです。",
                         check: "物体がすべっていて垂直抗力が30 N、動摩擦係数0.20の場合、動摩擦力の大きさは？",
                         answer: "0.20×30 = 6 Nです。")
        case .springForce:
            return .init(introduction: "フックの法則：ばねが自然長からxだけ伸びたとき、弾性力の大きさは F = k|x| です。",
                         explanation: "ばね定数kの単位はN/mです。伸びや縮みをmに換算します。自然長へ戻す方向の力がはたらき、弾性限度内の比例モデルです。",
                         example: "ばね定数100 N/mのばねを自然長から3 cm伸ばすと、0.03 m×100 = 3 Nです。",
                         check: "ばね定数80 N/mのばねを自然長から5 cm伸ばしたとき、弾性力の大きさは？",
                         answer: "80×0.05 = 4 Nです。")
        case .firstLawThermodynamics:
            return .init(introduction: "熱力学第一法則は、内部エネルギーの変化が熱と仕事によって決まることを表します。",
                         explanation: "ここでは系に加えた熱をQ、系が外部へした仕事をWとします。この符号の約束で ΔU = Q−W です。外部から系に仕事をする場合、Wは負になります。",
                         example: "気体が100 Jの熱を受け取り、外部に40 Jの仕事をすると、内部エネルギーは60 J増えます。",
                         check: "気体が120 Jの熱を受け取り、外部に50 Jの仕事をしたとき、内部エネルギーの変化は？",
                         answer: "120−50 = +70 Jです。")
        case .wavePeriod:
            return .init(introduction: "周期Tは1回振動するのにかかる時間、振動数fは1秒あたりの振動回数です。T = 1/f です。",
                         explanation: "周期の単位はs、振動数の単位はHzです。振動数が2倍になると周期は半分になります。波長は空間的な1周期の長さなので、時間の周期と区別します。",
                         example: "振動数5 Hzでは、1秒に5回振動するので周期は1/5 = 0.2 sです。",
                         check: "振動数4 Hzの波の周期は？",
                         answer: "1/4 = 0.25 sです。")
        case .waveInterference:
            return .init(introduction: "複数の波が重なると、変位は各波の変位の和になります。この重ね合わせによる強め合い・弱め合いを干渉といいます。",
                         explanation: "同じ方向に同じ大きさの変位を与える波は強め合い、逆方向に同じ大きさの変位を与える波はその瞬間に打ち消し合います。重なりが終わると理想的な線形媒質では各波は進み続けます。",
                         example: "ある位置で上向き3 cmの変位と下向き1 cmの変位が重なると、合成変位は上向き2 cmです。",
                         check: "ある点で同じ大きさの上向きと下向きの変位が重なりました。その瞬間の合成変位は？",
                         answer: "0です。波そのものが永遠に消えるという意味ではありません。")
        case .parallelResistance:
            return .init(introduction: "並列回路では各抵抗に同じ電圧がかかり、電流は枝分かれします。合成抵抗は 1/R = 1/R₁ + 1/R₂ です。",
                         explanation: "正の抵抗を並列に加えると電流の通り道が増えるので、合成抵抗はどの単独抵抗よりも小さくなります。",
                         example: "6 Ωと3 Ωの抵抗を並列にすると、1/R = 1/6+1/3 = 1/2 より2 Ωです。",
                         check: "4 Ωと4 Ωの抵抗を並列につないだとき、合成抵抗は？",
                         answer: "1/R = 1/4+1/4 = 1/2 より2 Ωです。")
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
