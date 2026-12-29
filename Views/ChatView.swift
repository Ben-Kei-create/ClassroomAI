// MARK: - Views/ChatView.swift
// 授業が行われるチャット画面

import SwiftUI

struct ChatView: View {
    let topic: Topic
    
    @StateObject private var viewModel = ChatViewModel()
    @AppStorage("selectedTeacher") private var selectedTeacherRawValue: String = Teacher.logical.rawValue
    
    @State private var inputText: String = ""
    @State private var selectedTag: UnderstandingTag = .question // デフォルトは「質問」
    
    private var selectedTeacher: Teacher {
        Teacher(rawValue: selectedTeacherRawValue) ?? .logical
    }
    
    var body: some View {
        VStack {
            // ヘッダー
            headerView
            
            // チャットメッセージ表示エリア
            ScrollViewReader { proxy in // iOS 14+
                ScrollView {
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
                .onChange(of: viewModel.messages.count) { _ in // iOS 14+
                    withAnimation {
                        proxy.scrollTo(viewModel.messages.last?.id, anchor: .bottom)
                    }
                }
            }
            
            // 入力エリア
            inputArea
        }
        .navigationTitle(topic.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.startLesson(topic: topic, teacher: selectedTeacher)
        }
        .onDisappear { viewModel.stop() }
    }
    
    private var headerView: some View {
        HStack {
            Text("教材モード:")
            Image(systemName: selectedTeacher.icon)
            Text(selectedTeacher.rawValue)
        }
        .font(.caption)
        .foregroundColor(.secondary)
        .padding(.top, 4)
    }
    
    private var inputArea: some View {
        VStack(spacing: 8) {
            Text("収録済み教材を表示します。自由質問のAI回答・自動採点は未対応です。").font(.caption).foregroundStyle(.secondary)
            if viewModel.showAnswer { Button("解答を確認") { viewModel.revealAnswer() }.buttonStyle(.borderedProminent) }
            // 理解度タグ
            HStack {
                ForEach([UnderstandingTag.understood, .soSo, .notUnderstood, .question], id: \.self) { tag in
                    Button(tag.rawValue) {
                        selectedTag = tag // タグ選択時にselectedTagを更新
                        if inputText.isEmpty && tag != .question { // テキストが空の場合はタグのみで送信
                            sendMessage()
                        }
                    }
                    .font(.caption)
                    .buttonStyle(.bordered)
                    .disabled(viewModel.isAITyping)
                    .accessibilityAddTraits(selectedTag == tag ? .isSelected : [])
                }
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
                .disabled(viewModel.isAITyping || inputText.count > 1000 || (inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedTag == .question)) // テキストが空で、かつタグが質問の場合は無効
            }
        }
        .padding()
        .background(.thinMaterial)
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