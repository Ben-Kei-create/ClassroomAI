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
                    Text("外部AI回答・自由記述採点は未対応です。収録済みの選択・計算問題のみ採点します。氏名・学校名などの個人情報は入力しないでください。入力を外部へ送信しません。会話と選択問題は授業画面または会話履歴から削除できます。計算練習と横断チェックの保存記録はそれぞれの画面から削除できます。端末のバックアップ設定は別途管理してください。")
                }
            }
            .navigationTitle("設定")
        }
    }
}