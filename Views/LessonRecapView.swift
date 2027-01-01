import SwiftUI
import ClassroomCore

struct LessonRecapView: View {
    let recap: LessonRecap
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
            Section("学習目標") { Text(recap.objective) }
            Section("この教材の記録") {
                Text(resultText).font(.headline)
                    .accessibilityIdentifier("recap-result")
                Text("選択問題の正解 \(recap.correctCount) / \(recap.attemptCount) 回")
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
    }
}
