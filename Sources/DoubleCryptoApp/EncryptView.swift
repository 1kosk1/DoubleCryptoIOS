import SwiftUI
import UniformTypeIdentifiers
import DoubleCryptoCore

struct EncryptView: View {
    let password: String
    @Environment(\.dismiss) private var dismiss

    @State private var inputURL: URL?
    @State private var useLevel2 = true
    @State private var isWorking = false
    @State private var resultMessage: String?
    @State private var showPicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Файл") {
                    Button("Выбрать файл…") { showPicker = true }
                    if let url = inputURL {
                        Text(url.lastPathComponent).font(.caption)
                    }
                }
                Section("Опции") {
                    Toggle("Визуальная обфускация (2-й уровень)", isOn: $useLevel2)
                    Text("Обфускация заменяет символы на иероглифы. Не повышает безопасность.")
                        .font(.caption).foregroundColor(.secondary)
                }
                Section {
                    Button(isWorking ? "Шифрование…" : "🚀 Зашифровать") { encrypt() }
                        .disabled(inputURL == nil || isWorking)
                }
                if let msg = resultMessage {
                    Section { Text(msg).font(.caption) }
                }
            }
            .navigationTitle("Шифрование")
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button("Отмена") { dismiss() } } }
            .fileImporter(isPresented: $showPicker, allowedContentTypes: [.data]) { result in
                if let url = try? result.get() {
                    inputURL = url
                }
            }
        }
    }

    private func encrypt() {
        guard let input = inputURL else { return }
        isWorking = true
        let output = input.deletingPathExtension()
            .appendingPathExtension("enc")
        Task.detached {
            do {
                let crypto = DoubleCrypto(password: password)
                try crypto.encryptFile(input: input, output: output, useLevel2: useLevel2)
                await MainActor.run {
                    resultMessage = "✅ Готово: \(output.lastPathComponent)"
                    isWorking = false
                }
            } catch {
                await MainActor.run {
                    resultMessage = "❌ Ошибка: \(error.localizedDescription)"
                    isWorking = false
                }
            }
        }
    }
}
