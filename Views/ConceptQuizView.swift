import SwiftUI
import ClassroomCore

struct ConceptQuizView: View {
    @State private var run = ConceptQuizRun()
    private let topics = MockData.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("力学・熱・波・電気の別問題12問。各問の最初の回答だけを集計します。")
                    .font(.subheadline).foregroundStyle(.secondary)
                if let question = run.current {
                    questionContent(question)
                } else {
                    summary
                }
                Text("この確認は自己学習用です。結果は保存されず、既存の選択・計算問題の成績には反映しません。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("横断理解チェック")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func questionContent(_ question: ConceptQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ProgressView(value: Double(run.answers.count), total: Double(run.questions.count))
            Text("\(run.index + 1) / \(run.questions.count) 問").font(.caption)
            Text(question.prompt).font(.headline)
            ForEach(question.choices) { choice in
                Button {
                    _ = run.answer(choice.id)
                } label: {
                    Text(choice.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
                .disabled(run.currentAnswer != nil)
            }
            if let answer = run.currentAnswer {
                Label(answer.isCorrect ? "正解" : "解説を確認", systemImage: answer.isCorrect ? "checkmark.circle" : "book")
                    .font(.headline)
                Text(answer.feedback)
                if !answer.isCorrect, let correct = question.choices.first(where: \.isCorrect) {
                    Text("正解：\(correct.text)").font(.subheadline.bold())
                    Text(correct.feedback)
                }
                Button(run.index + 1 == run.questions.count ? "結果を見る" : "次へ") { _ = run.advance() }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最初の回答で \(run.correctCount) / \(run.questions.count) 問正解").font(.title2.bold())
            if run.missedLessons.isEmpty {
                Text("今回の問題は全問正解です。別の問題でも確認してみましょう。")
            } else {
                Text("見直す教材").font(.headline)
                ForEach(topics.filter { run.missedLessons.contains($0.id) }) { topic in
                    NavigationLink(value: topic) { Text(topic.name) }
                }
            }
            Button("もう一度挑戦") { run = ConceptQuizRun() }.buttonStyle(.bordered)
        }
    }
}
