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
        case .heatCapacity:
            return build("比熱・質量・温度差から熱量を求められる", [], [
                ("4200 J", true, "Q = 200×4.2×5 = 4200 Jです。"),
                ("840 J", false, "200×4.2は1 Kあたりの熱容量です。温度差5 Kを掛けます。"),
                ("1000 J", false, "質量と温度差の積だけでなく比熱も掛けます。")])
        case .thermalEquilibrium:
            return build("熱収支と質量の違いを考慮して平衡温度を求められる", [.heatCapacity], [
                ("50 ℃", false, "単純平均は同じ質量の場合です。低温の水は2倍の質量です。"),
                ("40 ℃", true, "100×(80−40)=200×(40−20)で熱収支が成立します。"),
                ("60 ℃", false, "低温側の質量が大きいため、温度は低温側に近づきます。")])
        case .latentHeat:
            return build("状態変化の熱量を求め、温度上昇との違いを説明できる", [.heatCapacity], [
                ("334 J", false, "1 gあたりの熱量なので20 gを掛けます。"),
                ("0 J", false, "温度が変わらなくても融解には熱量が必要です。"),
                ("6680 J", true, "Q = mL = 20×334 = 6680 Jです。")])
        case .waveSpeed:
            return build("波の速さ・振動数・波長の関係を使える", [], [
                ("48 m", false, "波長を求めるときは速さを振動数で割ります。"),
                ("3 m", true, "λ = v/f = 12/4 = 3 mです。"),
                ("0.33 m", false, "振動数÷速さではなく速さ÷振動数です。")])
        case .soundFrequency:
            return build("音の高さと振幅を区別できる", [.waveSpeed], [
                ("1オクターブ高くなる", true, "振動数の比2:1は1オクターブです。"),
                ("音の高さは同じ", false, "振幅が同じでも振動数が変わると高さが変わります。"),
                ("1オクターブ低くなる", false, "振動数が増えると音は高くなります。")])
        case .waveReflection:
            return build("固定端反射での変位の反転を説明できる", [.waveSpeed], [
                ("下向きの谷", false, "これは自由端の場合です。固定端では変位が反転します。"),
                ("反射しない", false, "理想的な固定端では波は反射します。"),
                ("上向きの山", true, "固定端は変位0を保つため、反射波の変位が反転します。")])
        case .ohmsLaw:
            return build("電圧と抵抗から電流を計算できる", [], [
                ("24 A", false, "電流は電圧÷抵抗です。"),
                ("1.5 A", true, "I = V/R = 6/4 = 1.5 Aです。"),
                ("2 A", false, "電圧と抵抗を引き算しても電流にはなりません。")])
        case .seriesResistance:
            return build("直列回路の合成抵抗と電流を求められる", [.ohmsLaw], [
                ("2 A", true, "合成抵抗3+6=9 Ω、18/9 = 2 Aです。"),
                ("9 A", false, "9は電流ではなく合成抵抗の値（Ω）です。"),
                ("3 A", false, "6 Ωだけでなく3 Ωも抵抗に含めます。")])
        case .electricPower:
            return build("電力と時間から電気エネルギーを求められる", [.ohmsLaw], [
                ("6 J", false, "6は電力（W）です。使った時間を掛けてJにします。"),
                ("240 J", false, "電圧と時間だけではエネルギーが得られません。電流も掛けます。"),
                ("120 J", true, "P=12×0.5=6 W、E=6×20=120 Jです。")])
        case .kineticFriction:
            return build("動摩擦係数と垂直抗力から動摩擦力を求められる", [.force], [
                ("150 N", false, "垂直抗力を係数で割るのではなく掛けます。"),
                ("6 N", true, "0.20×30 = 6 Nです。"),
                ("30 N", false, "垂直抗力と動摩擦力は別の力です。")])
        case .springForce:
            return build("伸びをmに換算し弾性力を計算できる", [.force], [
                ("4 N", true, "5 cmは0.05 m。80×0.05 = 4 Nです。"),
                ("400 N", false, "cmをmに換算する必要があります。"),
                ("16 N", false, "ばね定数×伸び（m）で計算します。")])
        case .firstLawThermodynamics:
            return build("符号の約束を使って内部エネルギー変化を計算できる", [.heatCapacity, .work], [
                ("+170 J", false, "系が外部にした仕事は系のエネルギーを減らします。"),
                ("−70 J", false, "熱を受け取る量の方が大きいので増加します。"),
                ("+70 J", true, "受け取った熱120 Jから外部への仕事50 Jを引きます。")])
        case .wavePeriod:
            return build("振動数と周期の逆数関係を使える", [.waveSpeed], [
                ("4 s", false, "4は1秒あたりの振動数です。"),
                ("0.25 s", true, "T = 1/f = 1/4 = 0.25 sです。"),
                ("0.5 s", false, "振動数4 Hzは1秒に4回なので1回は1/4秒です。")])
        case .waveInterference:
            return build("重ね合わせによる合成変位を説明できる", [.waveSpeed], [
                ("2倍", false, "同じ方向の変位が重なる場合の答えです。"),
                ("永遠に波が消える", false, "その点・瞬間での合成変位を問うています。"),
                ("0", true, "大きさが等しく向きが逆なので和は0です。")])
        case .parallelResistance:
            return build("並列抵抗の合成抵抗を求められる", [.ohmsLaw, .seriesResistance], [
                ("2 Ω", true, "1/R=1/4+1/4=1/2 よりR=2 Ωです。"),
                ("8 Ω", false, "抵抗値を直接足すのは直列回路です。"),
                ("4 Ω", false, "同じ抵抗を並列に追加すると合成抵抗は半分になります。")])
        }
    }
}
