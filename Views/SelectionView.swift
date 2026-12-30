import SwiftUI
import ClassroomCore

struct SelectionView: View {
    let subjects = MockData.subjects
    @State private var progress: [LessonID: LessonProgress] = [:]
    @State private var numeric: [LessonID: NumericReview] = [:]
    @Environment(\.scenePhase) private var scenePhase

    private var topics: [Topic] {
        subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)
    }
    private var reviewTopics: [Topic] {
        topics.filter { progress[$0.id]?.status == .reviewNeeded }
    }
    private var recentlyCorrectCount: Int {
        progress.values.filter { $0.status == .recentlyCorrect }.count
    }
    private var unavailableCount: Int {
        progress.values.filter { $0.status == .unavailable }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section("学習の記録") {
                    Text("直近24時間の正解：\(recentlyCorrectCount) / \(topics.count)")
                    Text("復習の目安：\(reviewTopics.count) テーマ")
                    Text("同じ確認問題の記録です。習熟度の判定ではありません。")
                        .font(.caption).foregroundStyle(.secondary)
                    if unavailableCount > 0 {
                        Text("\(unavailableCount) 件の履歴を読み込めません。履歴は変更していません。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if !reviewTopics.isEmpty {
                    Section("復習する") {
                        ForEach(reviewTopics) { topic in
                            NavigationLink(value: topic) { topicRow(topic) }
                        }
                    }
                }
                Section("計算練習の記録") {
                    Text("直近24時間の今回ヒントなし正解：\(numeric.values.filter { $0.status == .recentlyCorrect }.count) / \(numeric.count)")
                    Text("同じ問題の記録です。「今回ヒントなし」はその画面内の利用状況だけで、習熟度の測定ではありません。")
                        .font(.caption).foregroundStyle(.secondary)
                    ForEach(topics.filter { numeric[$0.id]?.status == .reviewNeeded }) { topic in
                        NavigationLink(value: topic) {
                            Label(topic.name, systemImage: "arrow.clockwise")
                        }
                    }
                    if numeric.values.contains(where: { $0.status == .unavailable }) {
                        Text("読み込めない計算練習記録があります。").font(.caption).foregroundStyle(.secondary)
                    }
                }
                ForEach(subjects) { subject in
                    Section(header: Text(subject.name)) {
                        if subject.units.isEmpty { Text("準備中").foregroundStyle(.secondary) }
                        ForEach(subject.units) { unit in
                            if unit.classrooms.isEmpty {
                                Label(unit.name + "（準備中）", systemImage: "lock").foregroundStyle(.secondary)
                            } else {
                                NavigationLink(value: unit) { Text(unit.name) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("科目選択")
            .onAppear(perform: refresh)
            .onChange(of: scenePhase) { phase in if phase == .active { refresh() } }
            .refreshable { refresh() }
            .navigationDestination(for: Unit.self) { unit in
                List(unit.classrooms) { classroom in
                    NavigationLink(value: classroom) { Text(classroom.name) }
                }
                .navigationTitle(unit.name)
            }
            .navigationDestination(for: Classroom.self) { classroom in
                List(classroom.topics) { topic in
                    NavigationLink(value: topic) { topicRow(topic) }
                }
                .navigationTitle(classroom.name)
                .onAppear(perform: refresh)
                .refreshable { refresh() }
            }
            .navigationDestination(for: Topic.self) { topic in
                ChatView(topic: topic)
            }
        }
    }

    private func refresh() {
        progress = Dictionary(uniqueKeysWithValues: LocalSessionStore.applicationSupport.progress().map { ($0.lesson, $0) })
        numeric = Dictionary(uniqueKeysWithValues: LocalNumericStore.applicationSupport.reviews().map { ($0.lesson, $0) })
    }

    private func topicRow(_ topic: Topic) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(topic.name)
            Text(LessonCheck.check(for: topic.id).objective)
                .font(.caption).foregroundStyle(.secondary)
            if let record = progress[topic.id] {
                Text(statusText(record.status))
                    .font(.caption).foregroundStyle(.secondary)
                if record.attemptCount > 0 {
                    Text("正解 \(record.correctCount) / \(record.attemptCount) 回")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func statusText(_ status: ReviewStatus) -> String {
        switch status {
        case .notStarted: return "未学習"
        case .inProgress: return "学習中（未採点）"
        case .reviewNeeded: return "復習の目安"
        case .recentlyCorrect: return "直近24時間に正解"
        case .unavailable: return "履歴読込不可"
        }
    }
}
