import SwiftUI
import ClassroomCore

struct NumericPracticeView: View {
    let lesson: LessonID
    let exercise: NumericPractice
    private let store = LocalNumericStore.applicationSupport
    @Environment(\.dismiss) private var dismiss
    @FocusState private var answerFocused: Bool
    @State private var answer = ""
    @State private var submittedUnit = ""
    @State private var result: NumericResult?
    @State private var hintVisible = false
    @State private var explanationVisible = false
    @State private var assisted = false
    @State private var history: NumericHistory?
    @State private var errorMessage: String?
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("別の計算問題に挑戦").font(.title2.bold())
                    Text(exercise.prompt).font(.headline)
                    Text("数値を入力し、適切な単位を選びましょう。符号・小数点も使えます。同じ物理量の対応単位は換算して判定します。")
                        .font(.subheadline).foregroundStyle(.secondary)
                    HStack {
                        TextField("数値", text: $answer)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.numbersAndPunctuation)
                            .focused($answerFocused)
                            .accessibilityLabel("数値解答")
                            .accessibilityIdentifier("numeric-answer")
                            .onChange(of: answer) { _ in result = nil }
                        Button("入力を確定") { answerFocused = false }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("numeric-finish-input")
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("単位を選択").font(.headline)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 112))], spacing: 10) {
                            ForEach(exercise.unitOptions, id: \.self) { option in
                                Button {
                                    selectUnit(option)
                                } label: {
                                    Label(option, systemImage: submittedUnit == option ? "checkmark.circle.fill" : "circle")
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                }
                                .buttonStyle(.bordered)
                                .accessibilityIdentifier("numeric-unit-option-" + option)
                                .accessibilityAddTraits(submittedUnit == option ? .isSelected : [])
                            }
                        }
                        Text(submittedUnit.isEmpty ? "未選択" : "選択した単位： " + submittedUnit)
                            .font(.caption).foregroundStyle(.secondary)
                            .accessibilityIdentifier("numeric-selected-unit")
                    }
                    Button("採点する", action: grade)
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("numeric-grade")
                        .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || submittedUnit.isEmpty || result != nil)
                    if let result {
                        switch result {
                        case .correct:
                            Label("正解", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                                .accessibilityIdentifier("numeric-result")
                            Text(exercise.explanation)
                        case .wrongUnit:
                            Label("単位を見直しましょう", systemImage: "ruler")
                                .accessibilityIdentifier("numeric-result")
                            Text("求める物理量の単位と次元を考えましょう。")
                        case .incorrect:
                            Label("もう一度考えてみましょう", systemImage: "arrow.clockwise")
                                .accessibilityIdentifier("numeric-result")
                            Text(exercise.hint)
                        case .invalid:
                            Text("数値として読み取れません。例：−3、12.5。単位・分数・数式は入力しません。")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if hintVisible { Text(exercise.hint).padding(.vertical, 4) }
                    Button(hintVisible ? "ヒントを隠す" : "ヒントを見る") { hintVisible.toggle(); if hintVisible { assisted = true } }
                    if explanationVisible { Text(exercise.explanation).padding(.vertical, 4) }
                    Button(explanationVisible ? "解説を隠す" : "解説を見る（採点なし）") { explanationVisible.toggle(); if explanationVisible { assisted = true } }
                    if let history {
                        let independent = history.attempts.filter { $0.isCorrect && !$0.assisted }.count
                        Text("今回ヒントなし正解 \(independent) / \(history.attempts.count) 回")
                    }
                    if let errorMessage { Text(errorMessage).font(.caption).foregroundStyle(.red) }
                    Button("計算練習の記録を削除", role: .destructive) { confirmReset = true }
                    Text("正誤・日時・ヒントや解説の利用状況だけを端末に記録します。入力値は記録しません。選択問題の成績とは別です。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("計算練習")
            .onAppear(perform: reload)
            .confirmationDialog("計算練習の記録だけを削除しますか？", isPresented: $confirmReset) {
                Button("削除", role: .destructive) { resetHistory() }
                Button("キャンセル", role: .cancel) {}
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } } }
        }
    }
    private func reload() {
        do { history = try store.load(lesson); errorMessage = nil }
        catch { errorMessage = "記録を読み込めません。データは上書きされません。" }
    }

    private func selectUnit(_ option: String) {
        guard exercise.unitOptions.contains(option) else { return }
        answerFocused = false
        if submittedUnit != option {
            submittedUnit = option
            result = nil
        }
    }

    private func grade() {
        answerFocused = false
        let evaluated = exercise.evaluate(answer, submittedUnit: submittedUnit)
        result = evaluated
        guard evaluated != .invalid else { return }
        do {
            history = try store.append(evaluated, lesson: lesson, assisted: assisted)
            errorMessage = nil
        } catch {
            errorMessage = "採点しましたが、記録は保存できませんでした。記録は上書きされません。"
        }
        // Incorrect feedback contains a hint; correct feedback contains the solution.
        // Subsequent attempts in this presentation cannot count as hint-free.
        assisted = true
    }

    private func resetHistory() {
        do {
            try store.remove(lesson)
            history = nil
            errorMessage = nil
        } catch {
            errorMessage = "記録を削除できませんでした。"
        }
    }
}
