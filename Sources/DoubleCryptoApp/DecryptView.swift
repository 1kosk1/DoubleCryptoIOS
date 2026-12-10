import SwiftUI
import UniformTypeIdentifiers
import DoubleCryptoCore

struct DecryptView: View {
    let password: String
    @Environment(\.dismiss) private var dismiss

    @State private var inputURL: URL?
    @State private var isWorking = false
    @State private var resultMessage: String?
    @State private var showPicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Зашифрованный файл") {
                    Button("Выбрать файл…") { showPicker = true }
                    if let url = inputURL {
                        Text(url.lastPathComponent).font(.caption)
                    }
                }
                Section {
                    Button(isWorking ? "Расшифровка…" : "🔓 Расшифровать") { decrypt() }
                        .disabled(inputURL == nil || isWorking)
                }
                if let msg = resultMessage {
                    Section { Text(msg).font(.caption) }
                }
            }
            .navigationTitle("Расшифровка")
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button("Отмена") { dismiss() } } }
            .fileImporter(isPresented: $showPicker, allowedContentTypes: [.data]) { result in
                if let url = try? result.get() {
                    inputURL = url
                }
            }
        }
    }

    private func decrypt() {
        guard let input = inputURL else { return }
        isWorking = true
        let output = input.deletingPathExtension()
            .appendingPathExtension("dec")
        Task.detached {
            do {
                let crypto = DoubleCrypto(password: password)
                try crypto.decryptFile(input: input, output: output)
                await MainActor.run {
                    resultMessage = "✅ Готово: \(output.lastPathComponent)"
                    isWorking = false
                }
            } catch {
                await MainActor.run {
                    resultMessage = "❌ Ошибка: пароль неверен или файл повреждён"
                    isWorking = false
                }
            }
        }
    }
}
