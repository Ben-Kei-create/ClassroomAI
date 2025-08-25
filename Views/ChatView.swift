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
                    VStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            ChatBubble(message: message, teacher: selectedTeacher)
                                .id(message.id)
                        }
                        if viewModel.isAITyping {
                            ChatBubble(message: ChatMessage(text: "...", sender: .ai), teacher: selectedTeacher)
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
            viewModel.startLesson(topic: topic, teacher: selectedTeacher) // 選択された先生を渡す
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("先生:")
            Image(systemName: selectedTeacher.icon)
            Text(selectedTeacher.rawValue)
        }
        .font(.caption)
        .foregroundColor(.secondary)
        .padding(.top, 4)
    }
    
    private var inputArea: some View {
        VStack(spacing: 8) {
            // 理解度タグ
            HStack {
                ForEach([UnderstandingTag.understood, .soSo, .notUnderstood, .question], id: \.self) { tag in
                    Button(tag.rawValue) {
                        selectedTag = tag // タグ選択時にselectedTagを更新
                        if inputText.isEmpty { // テキストが空の場合はタグのみで送信
                            sendMessage()
                        }
                    }
                    .font(.caption)
                    .buttonStyle(.bordered)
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
                .disabled(inputText.isEmpty && selectedTag == .question) // テキストが空で、かつタグが質問の場合は無効
            }
        }
        .padding()
        .background(.thinMaterial)
    }
    
    private func sendMessage() { // 引数からtagを削除
        viewModel.sendMessage(text: inputText, tag: selectedTag, teacher: selectedTeacher) // selectedTagを使用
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
                if message.sender == .ai {
                    Text("先生")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                Text(message.text)
            }
            .padding(12)
            .background(bubbleBackgroundColor)
            .foregroundColor(.white)
            .cornerRadius(16)
            
            if message.sender == .ai {
                Spacer()
            }
        }
    }
    
    private var bubbleBackgroundColor: Color {
        switch message.sender {
        case .student:
            return .gray
        case .ai:
            return teacher.bubbleColor
        case .system:
            return .secondary
        }
    }
}