import SwiftUI
import ClassroomCore

struct ExplanationPracticeView: View {
    let topic: Topic
    let task: ExplanationTask
    @State private var check: ExplanationSelfCheck
    @State private var draft = ""

    init(topic: Topic) {
        self.topic = topic
        let task = ExplanationTask.task(for: topic.id)
        self.task = task
        _check = State(initialValue: .init(criteriaCount: task.criteria.count))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("自分の言葉で説明する").font(.title2.bold())
                Text(task.prompt).font(.headline)
                Text("先に口頭で説明するか、ここにメモを書いてください。氏名などの個人情報は入力しないでください。")
                    .font(.subheadline).foregroundStyle(.secondary)
                TextEditor(text: $draft)
                    .frame(minHeight: 120)
                    .padding(4)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.secondary))
                    .onChange(of: draft) { value in
                        if value.count > 1000 { draft = String(value.prefix(1000)) }
                    }
                    .accessibilityLabel("説明のメモ（保存しない）")
                Text("\(draft.count) / 1000 文字").font(.caption2).foregroundStyle(.secondary)
                if !check.revealed {
                    Button("確認ポイントを見る") { check.reveal() }
                        .buttonStyle(.borderedProminent)
                } else {
                    Text("自分の説明に含まれていたものを選びましょう。").font(.headline)
                    ForEach(task.criteria.indices, id: \.self) { index in
                        Button {
                            check.toggle(index)
                        } label: {
                            Label(task.criteria[index], systemImage: check.selected.contains(index) ? "checkmark.square" : "square")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                        .accessibilityAddTraits(check.selected.contains(index) ? .isSelected : [])
                    }
                    Text("自己確認した点：\(check.selected.count) / \(check.criteriaCount)")
                        .font(.subheadline)
                    Text("不足した点は教材を見直しましょう。これは自分で選んだ項目の数であり、正答数ではありません。")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("最初から説明する") { check.reset(); draft = "" }
                        .buttonStyle(.bordered)
                    NavigationLink { FormulaReferenceView() } label: { Text("公式・法則カードで見直す") }
                }
                Text("メモや自己確認は保存・送信されません。AI判定や成績への反映は行いません。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle(topic.name)
    }
}
