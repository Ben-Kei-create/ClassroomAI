// MARK: - Views/ContentView.swift
// アプリのメインView。タブで各画面を切り替える

import SwiftUI

struct ContentView: View {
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
    }
}