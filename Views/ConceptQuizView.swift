import SwiftUI
import ClassroomCore

struct ConceptQuizView: View {
    @State private var run = ConceptQuizRun()
    @State private var records: [ConceptRecord] = []
    @State private var errorMessage: String?
    @State private var historyVisible = false
    @State private var confirmReset = false
    private let store = LocalConceptStore.applicationSupport
    private let topics = BundledCurriculum.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)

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
                if let errorMessage { Text(errorMessage).font(.caption).foregroundStyle(.red) }
                Text("この確認は自己学習用です。完了した結果を任意で保存できます。同じ問題の結果であり、選択・計算問題の成績や習熟度には反映しません。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("横断理解チェック")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: reload)
        .toolbar { Button("保存記録") { historyVisible = true } }
        .sheet(isPresented: $historyVisible) { historySheet }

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
                    NavigationLink { ChatView(topic: topic) } label: { Text(topic.name) }
                            .accessibilityIdentifier("concept-related-" + topic.id.rawValue)
                }
            }
            if records.contains(where: { $0.id == run.id }) {
                Label("この結果は保存済み", systemImage: "checkmark.circle")
            } else {
                Button("今回の結果を端末に保存", action: saveResult).buttonStyle(.borderedProminent)
            }
            Button("もう一度挑戦") { run = ConceptQuizRun() }.buttonStyle(.bordered)
        }
    }
    private var historySheet: some View {
        NavigationStack {
            List {
                Section("保存した横断理解チェック") {
                    if records.isEmpty { Text("保存済みの結果はありません。") }
                    ForEach(records.reversed()) { record in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.savedAt, style: .date).font(.caption)
                            Text("\(record.correctCount) / \(record.answers.count) 問正解").font(.headline)
                            let missed = topics.filter { record.missedLessons.contains($0.id) }.map(\.name)
                            if !missed.isEmpty {
                                Text("見直す教材： " + missed.joined(separator: "・")).font(.caption)
                            }
                        }
                    }
                    if let errorMessage { Text(errorMessage).font(.caption).foregroundStyle(.red) }
                }
                Section {
                    Text("同一版の問題を繰り返した結果です。学習到達度の評価ではありません。")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("横断チェックの全保存記録を削除", role: .destructive) { confirmReset = true }
                }
            }
            .navigationTitle("保存記録")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("閉じる") { historyVisible = false } } }
            .confirmationDialog("横断チェックの保存記録だけを削除しますか？", isPresented: $confirmReset) {
                Button("削除", role: .destructive, action: resetHistory)
                Button("キャンセル", role: .cancel) {}
            }
        }
    }

    private func reload() {
        do { records = try store.load(); errorMessage = nil }
        catch { errorMessage = "保存記録を読み込めません。上書きは行いません。" }
    }

    private func saveResult() {
        guard let record = ConceptRecord(run: run) else { return }
        do { records = try store.save(record); errorMessage = nil }
        catch { errorMessage = "結果を保存できません。既存の記録を変更しません。" }
    }

    private func resetHistory() {
        do { try store.removeAll(); records = []; errorMessage = nil }
        catch { errorMessage = "保存記録を削除できませんでした。" }
    }
}
