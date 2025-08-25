// MARK: - Views/SettingsView.swift
// アプリの設定（先生の選択など）を行う画面

import SwiftUI

struct SettingsView: View {
    @AppStorage("selectedTeacher") private var selectedTeacherRawValue: String = Teacher.logical.rawValue

    var body: some View {
        NavigationStack { // iOS 16+
            Form {
                Section(header: Text("先生の設定")) {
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
                    Text("アプリバージョン: 1.0.0")
                }
            }
            .navigationTitle("設定")
        }
    }
}