import SwiftUI
import Charts
import ClassroomCore

struct PhysicsLabView: View {
    var body: some View {
        List {
            Section("関係をグラフで確かめる") {
                ForEach(PhysicsLab.allCases) { lab in
                    NavigationLink { PhysicsLabDetail(lab: lab) } label: {
                        VStack(alignment: .leading) {
                            Text(lab.title)
                            Text(lab.formula).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityIdentifier("lab-card-" + lab.id)
                }
            }
            Text("理想化した関係式を操作するシミュレーションです。実験測定値ではありません。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("物理ミニ実験")
    }
}

private struct PhysicsLabDetail: View {
    let lab: PhysicsLab
    @State private var x: Double
    @State private var parameter: Double

    init(lab: PhysicsLab) {
        self.lab = lab
        _x = State(initialValue: lab.defaultX)
        _parameter = State(initialValue: lab.defaultParameter)
    }

    private var topic: Topic? {
        BundledCurriculum.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics).first { $0.id == lab.lesson }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(lab.formula).font(.largeTitle.bold())
                Text(lab.condition).font(.subheadline).foregroundStyle(.secondary)
                slider(title: lab.parameterLabel, value: $parameter, range: lab.parameterRange, step: lab.parameterStep)
                slider(title: lab.xLabel, value: $x, range: lab.xRange, step: lab.xStep)
                if let value = lab.value(x: x, parameter: parameter) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(lab.yLabel).font(.caption)
                        Text(value.formatted(.number.precision(.fractionLength(0...2)))).font(.title2.bold())
                    }
                }
                graph
                Text("考えてみよう").font(.headline)
                Text(lab.observation)
                Button("初期値に戻す") { x = lab.defaultX; parameter = lab.defaultParameter }
                    .buttonStyle(.bordered)
                if let topic {
                    NavigationLink { ChatView(topic: topic) } label: { Text("関連教材： " + topic.name) }
                            .accessibilityIdentifier("lab-related-" + topic.id.rawValue)
                }
            }
            .padding()
        }
        .navigationTitle(lab.title)
    }

    private func slider(title: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title + " = " + value.wrappedValue.formatted(.number.precision(.fractionLength(0...2))))
            Slider(value: value, in: range, step: step)
                .accessibilityLabel(title)
        }
    }

    private var graph: some View {
        Chart {
            ForEach(lab.samples(parameter: parameter)) { point in
                LineMark(x: .value(lab.xLabel, point.x), y: .value(lab.yLabel, point.y))
            }
            if let value = lab.value(x: x, parameter: parameter) {
                PointMark(x: .value(lab.xLabel, x), y: .value(lab.yLabel, value))
                    .foregroundStyle(.orange)
                    .symbolSize(100)
            }
        }
        .chartXAxisLabel(lab.xLabel)
        .chartYAxisLabel(lab.yLabel)
        .chartXScale(domain: lab.xRange)
        .chartYScale(domain: lab.yRange)
        .frame(height: 240)
        .accessibilityLabel("関係式 " + lab.formula + " のグラフ。選択した数値はグラフの上に表示。")
    }
}
