// MARK: - Views/ContentView.swift
// アプリのメインView。タブで各画面を切り替える

import SwiftUI

struct ContentView: View {
    @AppStorage("privacyNoticeSeenV1") private var privacyNoticeSeen = false
    @State private var showPrivacyNotice = false
    var body: some View {
        TabView {
            SelectionView()
                .tabItem {
                    Label("授業", systemImage: "book.closed")
                }
            
            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gear")
                }
        }
        .onAppear { if !privacyNoticeSeen { showPrivacyNotice = true } }
        .alert("学習を始める前に", isPresented: $showPrivacyNotice) {
            Button("確認しました") { privacyNoticeSeen = true }
        } message: {
            Text("学校名・氏名・連絡先などの個人情報は入力しないでください。会話は端末内に保存されます。この教材版から外部AIへの送信は行いません。履歴は授業画面や会話履歴から削除できます。")
        }
    }
}