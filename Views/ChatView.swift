// MARK: - Views/ChatView.swift
// 授業が行われるチャット画面

import SwiftUI
import ClassroomCore

struct ChatView: View {
    let topic: Topic
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @StateObject private var viewModel = ChatViewModel()
    @AppStorage("selectedTeacher") private var selectedTeacherRawValue: String = Teacher.logical.rawValue
    
    @State private var inputText: String = ""
    @State private var confirmReset = false
    @State private var showNumericPractice = false
    @State private var selectedTag: UnderstandingTag = .question // デフォルトは「質問」
    
    private var selectedTeacher: Teacher {
        Teacher(rawValue: selectedTeacherRawValue) ?? .logical
    }
    
    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                accessibleLesson
            } else {
                VStack {
                    headerView
                    ScrollViewReader { proxy in
                        ScrollView { messageList }
                            .onChange(of: viewModel.messages.count) { _ in
                                withAnimation { proxy.scrollTo(viewModel.messages.last?.id, anchor: .bottom) }
                            }
                    }
                    inputArea
                }
            }
        }
        .navigationTitle(topic.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            NavigationLink {
                ExplanationPracticeView(topic: topic)
            } label: {
                Image(systemName: "text.bubble").accessibilityLabel("自分の言葉で説明")
            }
            if NumericPractice.exercise(for: topic.id) != nil {
                Button("計算練習") { showNumericPractice = true }
                    .accessibilityIdentifier("lesson-numeric-practice")
            }
            Button("履歴削除", role: .destructive) { confirmReset = true }
        }
        .sheet(isPresented: $showNumericPractice) {
            if let exercise = NumericPractice.exercise(for: topic.id) {
                NumericPracticeView(lesson: topic.id, exercise: exercise)
            }
        }
        .confirmationDialog("この授業の会話・選択問題履歴を削除しますか？ 計算練習の記録は別に削除できます。", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("削除して最初から", role: .destructive) { viewModel.resetLesson(teacher: selectedTeacher) }
            Button("キャンセル", role: .cancel) {}
        }
        .onAppear {
            viewModel.startLesson(topic: topic, teacher: selectedTeacher)
        }
        .onDisappear { viewModel.stop() }
    }
    
    // At accessibility sizes, a fixed composer can consume the whole screen.
    // Give the complete lesson and all response controls a single scroll surface.
    private var accessibleLesson: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    headerView
                    messageList
                    inputArea.id("lesson-input")
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    withAnimation { proxy.scrollTo("lesson-input", anchor: .top) }
                } label: {
                    Label("回答・入力へ", systemImage: "arrow.down")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .padding(8)
                .background(.thinMaterial)
                .accessibilityIdentifier("lesson-accessible-input")
            }
            .onChange(of: viewModel.messages.count) { _ in
                if let last = viewModel.messages.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .top) }
                }
            }
        }
    }

    private var messageList: some View {
        LazyVStack(spacing: 12) {
            ForEach(viewModel.messages) { message in
                ChatBubble(message: message, teacher: selectedTeacher)
                    .id(message.id)
            }
            if viewModel.isAITyping {
                ChatBubble(message: ChatMessage(text: "...", sender: .tutor), teacher: selectedTeacher)
            }
        }
        .padding(.horizontal)
    }

    private var headerView: some View {
        VStack(spacing: 4) {
          HStack {
            Text("教材モード:")
            Image(systemName: selectedTeacher.icon)
            Text(selectedTeacher.rawValue)
          }
          Text("目標："+LessonCheck.check(for: topic.id).objective)
            .accessibilityLabel("学習目標："+LessonCheck.check(for: topic.id).objective)
          if let session = viewModel.session {
              NavigationLink {
                  LessonRecapView(recap: LessonRecap(session: session))
              } label: {
                  Label("振り返り・前提教材", systemImage: "list.bullet.rectangle")
              }
              .accessibilityIdentifier("lesson-recap")
          }
        }
        .font(.caption)
        .foregroundColor(.secondary)
        .padding(.top, 4)
    }
    
    private var inputArea: some View {
        VStack(spacing: 8) {
            Text("収録済み教材を表示します。自由質問のAI回答は未対応です。この画面では選択式問題を採点します。").font(.caption).foregroundStyle(.secondary)
            if let error = viewModel.errorMessage { Text(error).font(.caption).foregroundStyle(.red) }
            if viewModel.canRetry { Button("教材を再試行") { viewModel.retry() } }
            if viewModel.session == nil && viewModel.errorMessage != nil { Button("履歴を再読込") { viewModel.startLesson(topic: topic, teacher: selectedTeacher) } }
            if let session = viewModel.session {
                if let last = session.checkAttempts?.last {
                    Label(last.isCorrect ? "直近の回答：正解" : "直近の回答：誤答", systemImage: last.isCorrect ? "checkmark.circle" : "arrow.clockwise").font(.caption)
                        .accessibilityIdentifier("lesson-last-result")
                } else if session.revealedAnswer {
                    Label("解答を閲覧済み（未採点）", systemImage: "book").font(.caption)
                }
                if !viewModel.showAnswer {
                    Button("確認問題に挑戦") {
                        _ = viewModel.sendMessage(text: "", tag: .understood, teacher: selectedTeacher)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("lesson-check-start")
                    .disabled(!viewModel.canSend)
                }
            }
            if viewModel.showAnswer {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(LessonCheck.check(for: topic.id).choices) { choice in
                        Button(choice.text) { viewModel.answerChoice(choice.id) }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("lesson-choice-" + choice.id)
                    }
                    Button("解答を見る（採点なし）") { viewModel.revealAnswer() }
                        .font(.caption)
                }
            }
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 8) { understandingButtons }
            } else {
                HStack { understandingButtons }
            }

            // テキスト入力と送信
            HStack {
                TextField("メッセージを入力...", text: $inputText, axis: .vertical) // iOS 16+
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...5)
                
                Button(action: {
                    sendMessage() // selectedTagを使用
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                }
                .accessibilityLabel("メッセージを送信")
                .disabled(!viewModel.canSend || inputText.count > 1000 || (inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedTag == .question)) // テキストが空で、かつタグが質問の場合は無効
            }
        }
        .padding()
        .background(.thinMaterial)
    }
    
    private var understandingButtons: some View {
        ForEach([UnderstandingTag.understood, .soSo, .notUnderstood, .question], id: \.self) { tag in
            Button {
                selectedTag = tag
                if inputText.isEmpty && tag != .question { sendMessage() }
            } label: {
                Text(tag.rawValue)
                    .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : nil,
                           minHeight: dynamicTypeSize.isAccessibilitySize ? 44 : nil)
            }
            .font(.caption)
            .buttonStyle(.bordered)
            .disabled(!viewModel.canSend)
            .accessibilityAddTraits(selectedTag == tag ? .isSelected : [])
        }
    }

    private func sendMessage() { // 引数からtagを削除
        guard viewModel.sendMessage(text: inputText, tag: selectedTag, teacher: selectedTeacher) else { return }
        inputText = ""
        selectedTag = .question // 送信後、デフォルトに戻す
    }
}

// MARK: - Chat Bubble View
struct ChatBubble: View {
    let message: ChatMessage
    let teacher: Teacher
    
    var body: some View {
        HStack {
            if message.sender == .student {
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                if message.sender == .tutor {
                    Text("収録教材")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                Text(message.text)
            }
            .padding(12)
            .background(bubbleBackgroundColor)
            .foregroundColor(.white)
            .cornerRadius(16)
            
            if message.sender == .tutor {
                Spacer()
            }
        }
    }
    
    private var bubbleBackgroundColor: Color {
        switch message.sender {
        case .student:
            return .gray
        case .tutor:
            return teacher.bubbleColor
        case .system:
            return .secondary
        }
    }
}