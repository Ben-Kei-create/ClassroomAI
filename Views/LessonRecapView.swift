import SwiftUI
import ClassroomCore

struct LessonRecapView: View {
    let recap: LessonRecap
    @State private var showNumeric = false
    private let topics = BundledCurriculum.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)

    private var resultText: String {
        switch recap.result {
        case .noGrade: return "選択問題は未採点"
        case .viewedAnswer: return "解答を閲覧済み（未採点）"
        case .incorrect: return "直近の採点：誤答"
        case .correct: return "直近の採点：正解"
        }
    }

    var body: some View {
        List {
            Section("学習目標") {
                Text(recap.objective)
                Text("この授業の確認：選択問題に正解し、理由を自分の言葉で説明できるか確かめましょう。説明は自己確認で、授業の修了や習熟を自動判定しません。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("この教材の記録") {
                Text(resultText).font(.headline)
                    .accessibilityIdentifier("recap-result")
                Text("選択問題の正解 \(recap.correctCount) / \(recap.attemptCount) 回")
                if let first = recap.firstAttemptCorrect {
                    Text(first ? "最初の保存回答：正解" : "最初の保存回答：誤答")
                        .accessibilityIdentifier("recap-first-attempt")
                    if recap.correctedAfterError {
                        Text("誤答後に正解できました。同じ問題の再回答です。")
                            .accessibilityIdentifier("recap-corrected")
                    }
                    Text("最初の保存回答でも、解説を見ずに答えたことや初見だったことは確認できません。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if recap.isInterrupted { Text("応答が中断しています。授業へ戻ると再開できます。") }
                if let feedback = recap.latestChoiceFeedback {
                    Text(feedback).accessibilityIdentifier("recap-feedback")
                }
                Text("同じ確認問題について保存された結果です。習熟度や自由記述の理解度を評価したものではありません。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("次に見直す") {
                if recap.result == .correct {
                    Text("別の計算練習や自分の言葉での説明にも挑戦しましょう。")
                } else {
                    Text("説明を見直し、必要なら前提教材を学んでから確認問題に再挑戦しましょう。")
                }
                if let topic = topics.first(where: { $0.id == recap.lesson }) {
                    NavigationLink { ExplanationPracticeView(topic: topic) } label: {
                        Label("自分の言葉で理由を説明する", systemImage: "text.bubble")
                    }
                    .accessibilityIdentifier("recap-explanation")
                    if NumericPractice.exercise(for: recap.lesson) != nil {
                        Button { showNumeric = true } label: {
                            Label("別の計算問題で試す", systemImage: "function")
                        }
                        .accessibilityIdentifier("recap-numeric")
                    }
                }
                if recap.prerequisites.isEmpty {
                    Text("この教材に指定された前提教材はありません。")
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(recap.prerequisites, id: \.self) { lesson in
                        if let topic = topics.first(where: { $0.id == lesson }) {
                            NavigationLink { ChatView(topic: topic) } label: {
                                Text("前提： " + topic.name)
                            }
                            .accessibilityIdentifier("recap-prerequisite-" + lesson.rawValue)
                        }
                    }
                }
            }
        }
        .navigationTitle("学習の振り返り")
        .sheet(isPresented: $showNumeric) {
            if let exercise = NumericPractice.exercise(for: recap.lesson) {
                NumericPracticeView(lesson: recap.lesson, exercise: exercise)
            }
        }
    }
}
