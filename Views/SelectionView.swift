import SwiftUI
import ClassroomCore

struct SelectionView: View {
    let subjects = BundledCurriculum.subjects
    @State private var progress: [LessonID: LessonProgress] = [:]
    @State private var numeric: [LessonID: NumericReview] = [:]
    @State private var searchQuery = ""
    @State private var selectedNumeric: Topic?
    @Environment(\.scenePhase) private var scenePhase

    private var topics: [Topic] {
        subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)
    }
    private var suggestions: [StudySuggestion] {
        StudyPlan.suggestions(lessons: topics.map(\.id), progress: progress, numeric: numeric)
    }
    private var matchingTopics: [Topic] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        return topics.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            LessonCheck.check(for: $0.id).objective.localizedCaseInsensitiveContains(query)
        }
    }
    private func topic(for id: LessonID) -> Topic? {
        topics.first { $0.id == id }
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
                if BundledCurriculum.hasLoadError {
                    Section("教材を読み込めません") {
                        Text("収録データを確認できませんでした。保存済みの学習記録は変更していません。")
                    }
                } else if !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Section("教材検索") {
                        if matchingTopics.isEmpty { Text("一致する教材がありません。") }
                        ForEach(matchingTopics) { topic in
                            NavigationLink(value: topic) { topicRow(topic) }
                        }
                    }
                } else {
                    homeSections
                }
            }
            .navigationTitle("科目選択")
            .searchable(text: $searchQuery, prompt: "教材名・学習目標")
            .sheet(item: $selectedNumeric, onDismiss: refresh) { topic in
                if let exercise = NumericPractice.exercise(for: topic.id) {
                    NumericPracticeView(lesson: topic.id, exercise: exercise)
                }
            }
            .onAppear(perform: refresh)
            .onChange(of: scenePhase) { phase in if phase == .active { refresh() } }
            .refreshable { refresh() }
            .navigationDestination(for: Unit.self) { unit in
                List {
                    Section("単元の目標") { Text(unit.objective).accessibilityIdentifier("curriculum-unit-objective") }
                    Section("学習前に確認すること") {
                        Text(unit.prerequisiteNote)
                            .accessibilityIdentifier("curriculum-unit-prerequisite")
                        ForEach(unit.prerequisiteLessons, id: \.self) { lesson in
                            if let prerequisite = topic(for: lesson) {
                                NavigationLink(value: prerequisite) {
                                    Label(prerequisite.name + "を復習", systemImage: "arrow.uturn.backward")
                                }
                                .accessibilityIdentifier("unit-prerequisite-" + lesson.rawValue)
                            }
                        }
                        Text("復習は任意です。どの教材からでも学習できます。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(unit.classrooms) { classroom in
                        NavigationLink(value: classroom) { Text(classroom.name) }
                            .accessibilityIdentifier("curriculum-classroom-" + classroom.id)
                    }
                }
                .navigationTitle(unit.name)
            }
            .navigationDestination(for: Classroom.self) { classroom in
                List(classroom.topics) { topic in
                    NavigationLink(value: topic) { topicRow(topic) }
                        .accessibilityIdentifier("classroom-topic-" + topic.id.rawValue)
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

    @ViewBuilder private var homeSections: some View {
        Section("学習履歴の管理") {
            NavigationLink { SessionHistoryView() } label: {
                Label("会話履歴を確認・再開", systemImage: "clock")
            }
            .accessibilityIdentifier("history-list")
        }
        Section("公式・法則カード") {
            NavigationLink { FormulaReferenceView() } label: {
                Label("24テーマの公式・単位・条件", systemImage: "function")
            }
            .accessibilityIdentifier("formula-list")
        }
        Section("物理ミニ実験") {
            NavigationLink { PhysicsLabView() } label: {
                Label("4分野の関係式を操作する", systemImage: "chart.xyaxis.line")
            }
            .accessibilityIdentifier("lab-list")
        }
        Section("横断理解チェック") {
            NavigationLink { ConceptQuizView() } label: {
                Label("別問題12問に挑戦", systemImage: "list.bullet.clipboard")
            }
            Text("4分野の理解を、学習済みの確認問題とは異なる設問で確かめます。")
                .font(.caption).foregroundStyle(.secondary)
        }
        if !suggestions.isEmpty {
            Section("次に学ぶおすすめ") {
                ForEach(suggestions) { suggestion in
                    if let topic = topic(for: suggestion.lesson) {
                        if suggestion.action == .reviewNumeric {
                            Button { selectedNumeric = topic } label: { suggestionRow(topic, action: suggestion.action) }
                        } else {
                            NavigationLink(value: topic) { suggestionRow(topic, action: suggestion.action) }
                                .accessibilityIdentifier("suggestion-" + suggestion.id)
                        }
                    }
                }
                Text("復習・学習中・未学習の順。前提教材の直近正解を参考にしますが、教材の選択は自由です。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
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
                Button { selectedNumeric = topic } label: {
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
                            .accessibilityIdentifier("curriculum-unit-" + unit.id)
                    }
                }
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
            let prerequisites = LessonCheck.check(for: topic.id).prerequisites.compactMap { self.topic(for: $0)?.name }
            if !prerequisites.isEmpty {
                Text("前提： " + prerequisites.joined(separator: "・"))
                    .font(.caption2).foregroundStyle(.secondary)
            }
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

    private func suggestionRow(_ topic: Topic, action: StudyAction) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(topic.name)
            Text(actionText(action)).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func actionText(_ action: StudyAction) -> String {
        switch action {
        case .reviewChoice: return "確認問題を復習"
        case .reviewNumeric: return "計算練習を復習"
        case .continueLesson: return "学習中の教材を再開"
        case .startLesson: return "未学習の教材へ"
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
