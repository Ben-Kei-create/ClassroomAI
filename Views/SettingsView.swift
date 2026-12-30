// MARK: - Views/SettingsView.swift
// アプリの設定（先生の選択など）を行う画面

import SwiftUI

struct SettingsView: View {
    @AppStorage("selectedTeacher") private var selectedTeacherRawValue: String = Teacher.logical.rawValue

    var body: some View {
        NavigationStack { // iOS 16+
            Form {
                Section(header: Text("教材の表示スタイル")) {
                    Picker("先生のタイプ", selection: $selectedTeacherRawValue) {
                        ForEach(Teacher.allCases) { teacher in
                            HStack {
                                Image(systemName: teacher.icon)
                                Text(teacher.rawValue)
                            }
                            .tag(teacher.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                
                Section(header: Text("情報")) {
                    Text("オフライン教材版")
                    Text("ネットワーク通信、AI回答・自由記述採点は未対応です。選択問題のみ採点します。学習履歴は端末内に保存します。入力は外部へ送信しません。授業画面から履歴を削除できます。")
                }
            }
            .navigationTitle("設定")
        }
    }
}