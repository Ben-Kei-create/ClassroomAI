import SwiftUI
import ClassroomCore

struct NumericPracticeView: View {
    let exercise: NumericPractice
    @Environment(\.dismiss) private var dismiss
    @State private var answer = ""
    @State private var result: NumericResult?
    @State private var hintVisible = false
    @State private var explanationVisible = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("別の計算問題に挑戦").font(.title2.bold())
                    Text(exercise.prompt).font(.headline)
                    Text("数値だけを入力してください。単位は右に表示しています。符号と小数点も使えます。")
                        .font(.subheadline).foregroundStyle(.secondary)
                    HStack {
                        TextField("数値", text: $answer)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numbersAndPunctuation)
                            .accessibilityLabel("数値解答")
                            .onChange(of: answer) { _ in result = nil }
                        Text(exercise.unit).font(.headline)
                    }
                    Button("採点する") { result = exercise.evaluate(answer) }
                        .buttonStyle(.borderedProminent)
                        .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if let result {
                        switch result {
                        case .correct:
                            Label("正解", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                            Text(exercise.explanation)
                        case .incorrect:
                            Label("もう一度考えてみましょう", systemImage: "arrow.clockwise")
                            Text(exercise.hint)
                        case .invalid:
                            Text("数値として読み取れません。例：−3、12.5。単位・分数・数式は入力しません。")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if hintVisible { Text(exercise.hint).padding(.vertical, 4) }
                    Button(hintVisible ? "ヒントを隠す" : "ヒントを見る") { hintVisible.toggle() }
                    if explanationVisible { Text(exercise.explanation).padding(.vertical, 4) }
                    Button(explanationVisible ? "解説を隠す" : "解説を見る（採点なし）") { explanationVisible.toggle() }
                    Text("計算練習は自己学習用です。回答は保存されず、確認問題の成績や復習記録には反映しません。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("計算練習")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } } }
        }
    }
}
