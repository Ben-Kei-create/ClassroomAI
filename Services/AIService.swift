// MARK: - Services/AIService.swift
// AI (GPT/Gemini) との連携を担当するサービス

import Foundation

class AIService {
    
    /// AIからの応答を生成する
    /// - Parameters:
    ///   - topic: 現在の学習トピック
    ///   - history: これまでのチャット履歴
    ///   - studentAnswer: 生徒の最新の回答
    ///   - teacher: 選択された先生のタイプ
    /// - Returns: AIが生成した次のメッセージ
    func generateResponse(
        topic: Topic,
        history: [ChatMessage],
        studentAnswer: StudentAnswer,
        teacher: Teacher
    ) async -> String {
        
        // --- ここでAIへのプロンプトを生成 ---
        let prompt = buildPrompt(topic: topic, history: history, studentAnswer: studentAnswer, teacher: teacher)
        print("--- Generated Prompt ---")
        print(prompt)
        print("------------------------")
        
        // MVPのため、実際のAPIコールは行わない
        // ネットワーク通信をシミュレートするために少し待つ
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        
        // ダミーの応答を返す
        let dummyResponse = """
        良い質問ですね！\(studentAnswer.freeText ?? "")についてですね。
        それは、\(teacher.rawValue)として解説すると、こういうことです...（ここにAIの解説が入ります）。
        あなたの理解度は「\(studentAnswer.tag.rawValue)」のようですね。
        では、次のステップに進みましょうか？
        """
        return dummyResponse
    }

    /// AIに送信するプロンプトを組み立てる関数
    private func buildPrompt(
        topic: Topic,
        history: [ChatMessage],
        studentAnswer: StudentAnswer,
        teacher: Teacher
    ) -> String {
        
        // 1. AIの役割設定（ペルソナ）
        let roleSetup = teacher.personaPrompt
        
        // 2. 授業のコンテキスト設定
        let context = """
        # 授業コンテキスト
        - 科目: 高校物理
        - トピック: \(topic.name)
        - 授業時間: 最大30分
        - 目標: 生徒がチャット形式で対話しながら、トピックの基礎を理解すること。
        """
        
        // 3. チャット履歴の整形
        let historyText = history.map {
            message in
            "\(message.sender == .ai ? "先生" : "生徒"): \(message.text)"
        }.joined(separator: "\n")
        
        // 4. 生徒の最新の回答
        let latestAnswer = """
        # 生徒の最新の反応
        - 理解度タグ: \(studentAnswer.tag.rawValue)
        - 自由記述: \(studentAnswer.freeText ?? "（特になし）")
        """
        
        // 5. AIへの指示
        let instruction = """
        # あなたへの指示
        上記の役割とコンテキストに基づき、チャット履歴と生徒の最新の反応を踏まえて、次の応答メッセージを生成してください。
        - 生徒の理解度に応じて、補足説明、新しい質問、または次の概念の説明を行ってください。
        - メッセージは先生のペルソナに沿った口調で、自然な会話になるようにしてください。
        - 応答は200文字以内の短いテキストにしてください。
        """
        
        return """
        \(roleSetup)

        \(context)

        # これまでの会話
        \(historyText)

        \(latestAnswer)

        \(instruction)
        """
    }
}
