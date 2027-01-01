import SwiftUI
import ClassroomCore

struct SessionHistoryView: View {
    private enum Period: String, CaseIterable, Identifiable {
        case all = "全期間"
        case week = "過去7日"
        case month = "過去30日"
        var id: String { rawValue }
        func since(now: Date) -> Date? {
            switch self {
            case .all: return nil
            case .week: return now.addingTimeInterval(-7 * 86400)
            case .month: return now.addingTimeInterval(-30 * 86400)
            }
        }
    }

    @State private var snapshot = SessionHistorySnapshot()
    @State private var domain: ReferenceDomain?
    @State private var period: Period = .all
    @State private var errorMessage: String?
    @State private var pendingDeletion: LessonID?
    @State private var confirmDeletion = false

    private let store = LocalSessionStore.applicationSupport
    private let topics = BundledCurriculum.subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)

    private var filtered: [SessionSummary] {
        let ids = domain.map { selected in Set(FormulaCard.all.filter { $0.domain == selected }.map(\.lesson)) }
        return snapshot.filtered(lessons: ids, since: period.since(now: Date()))
    }

    var body: some View {
        List {
            Section("絞り込み") {
                Picker("分野", selection: $domain) {
                    Text("すべて").tag(Optional<ReferenceDomain>.none)
                    ForEach(ReferenceDomain.allCases) { item in Text(item.rawValue).tag(Optional(item)) }
                }
                Picker("最終更新日", selection: $period) {
                    ForEach(Period.allCases) { item in Text(item.rawValue).tag(item) }
                }
            }
            Section("保存した会話・選択問題") {
                if filtered.isEmpty { Text("該当する保存履歴はありません。") }
                ForEach(filtered) { record in
                    if let topic = topic(record.lesson) {
                        NavigationLink { ChatView(topic: topic) } label: { row(topic, record) }
                            .accessibilityIdentifier("history-lesson-" + record.lesson.rawValue)
                            .swipeActions {
                                Button(role: .destructive) {
                                    pendingDeletion = record.lesson
                                    confirmDeletion = true
                                } label: { Label("削除", systemImage: "trash") }
                            }
                            .contextMenu {
                                Button("この会話履歴を削除", role: .destructive) {
                                    pendingDeletion = record.lesson
                                    confirmDeletion = true
                                }
                            }
                    }
                }
            }
            if !snapshot.unavailable.isEmpty {
                Section("読み込めない履歴（更新日不明）") {
                    ForEach(snapshot.unavailable, id: \.self) { lesson in
                        if let topic = topic(lesson) {
                            NavigationLink { ChatView(topic: topic) } label: { Label(topic.name, systemImage: "exclamationmark.triangle") }
                        }
                    }
                    Text("履歴の読み込みに失敗しました。自動で変更・削除することはありません。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            if let errorMessage { Text(errorMessage).foregroundStyle(.red) }
            Text("削除は選択した会話・選択問題だけに適用されます。計算練習・横断チェックの記録は保持されます。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("会話履歴")
        .onAppear(perform: refresh)
        .refreshable { refresh() }
        .confirmationDialog("「" + (pendingDeletion.flatMap { topic($0)?.name } ?? "教材") + "」の会話・選択問題履歴を削除しますか？", isPresented: $confirmDeletion) {
            Button("削除する", role: .destructive, action: deleteSelected)
            Button("キャンセル", role: .cancel) { pendingDeletion = nil }
        }
    }

    private func topic(_ lesson: LessonID) -> Topic? {
        topics.first { $0.id == lesson }
    }

    private func row(_ topic: Topic, _ record: SessionSummary) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(topic.name).font(.headline)
            Text("最終更新： " + record.updatedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption).foregroundStyle(.secondary)
            Text("正解 \(record.correctCount) / \(record.attemptCount) 回・メッセージ \(record.messageCount) 件")
                .font(.caption).foregroundStyle(.secondary)
            if record.isInterrupted {
                Label("中断した授業を再開可能", systemImage: "pause.circle").font(.caption)
            }
        }
    }

    private func refresh() {
        snapshot = store.historySnapshot()
        errorMessage = nil
    }

    private func deleteSelected() {
        guard let lesson = pendingDeletion else { return }
        defer { pendingDeletion = nil }
        do { try store.remove(lesson); refresh() }
        catch { errorMessage = "会話履歴を削除できませんでした。" }
    }
}
