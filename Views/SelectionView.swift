// MARK: - Views/SelectionView.swift
// 学習する科目や単元を選択する画面

import SwiftUI
import ClassroomCore

struct SelectionView: View {
    let subjects = MockData.subjects
    
    var body: some View {
        NavigationStack { // iOS 16+
            List(subjects) { subject in
                Section(header: Text(subject.name)) {
                    if subject.units.isEmpty { Text("準備中").foregroundStyle(.secondary) }
                    ForEach(subject.units) { unit in
                        if unit.classrooms.isEmpty {
                            Label(unit.name + "（準備中）", systemImage: "lock").foregroundStyle(.secondary)
                        } else {
                            NavigationLink(value: unit) { Text(unit.name) }
                        }
                    }
                }
            }
            .navigationTitle("科目選択")
            .navigationDestination(for: Unit.self) { unit in // iOS 16+
                List(unit.classrooms) { classroom in
                    NavigationLink(value: classroom) {
                        Text(classroom.name)
                    }
                }
                .navigationTitle(unit.name)
            }
            .navigationDestination(for: Classroom.self) { classroom in // iOS 16+
                List(classroom.topics) { topic in
                    NavigationLink(value: topic) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(topic.name)
                            Text(LessonCheck.check(for: topic.id).objective)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle(classroom.name)
            }
            .navigationDestination(for: Topic.self) { topic in // iOS 16+
                ChatView(topic: topic)
            }
        }
    }
}