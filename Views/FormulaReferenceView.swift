import SwiftUI
import ClassroomCore

struct FormulaReferenceView: View {
    @State private var query = ""

    var body: some View {
        let matches = FormulaCard.search(query)
        List {
            if matches.isEmpty { Text("一致するカードがありません。") }
            ForEach(ReferenceDomain.allCases) { domain in
                let cards = matches.filter { $0.domain == domain }
                if !cards.isEmpty {
                    Section(domain.rawValue) {
                        ForEach(cards) { card in
                            NavigationLink { FormulaRecallView(card: card) } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.title)
                                    Text(card.recall).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .accessibilityIdentifier("formula-card-" + card.lesson.rawValue)
                        }
                    }
                }
            }
        }
        .navigationTitle("公式・法則カード")
        .searchable(text: $query, prompt: "名称・記号・単位・条件")
    }
}

private struct FormulaRecallView: View {
    let card: FormulaCard
    @State private var revealed = false
    private var topic: Topic? {
        BundledCurriculum.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics).first { $0.id == card.lesson }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(card.recall).font(.title2.bold())
                Text("まず自分で思い出してから、答えと条件を確かめましょう。")
                    .font(.subheadline).foregroundStyle(.secondary)
                Button(revealed ? "答えを隠す" : "公式・法則を見る") { revealed.toggle() }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("formula-reveal")
                    .accessibilityAddTraits(revealed ? .isSelected : [])
                if revealed {
                    Text(card.relationship).font(.title2.monospaced().bold())
                    section("記号・単位", card.symbols)
                    section("成立する条件", card.condition)
                    section("よくある誤解", card.caution)
                    if let topic {
                        NavigationLink { ChatView(topic: topic) } label: { Text("詳しく学ぶ： " + topic.name) }
                            .accessibilityIdentifier("formula-related-" + topic.id.rawValue)
                    }
                }
                Text("自己学習用の参照カードです。採点や履歴保存は行いません。").font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle(card.title)
    }

    private func section(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(detail)
        }
    }
}
