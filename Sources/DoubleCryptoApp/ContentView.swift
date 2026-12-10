import SwiftUI
import DoubleCryptoCore

struct ContentView: View {
    @State private var password = ""
    @State private var showEncrypt = false
    @State private var showDecrypt = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                SecureField("🔑 Пароль", text: $password)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                Button("📄 Зашифровать") { showEncrypt = true }
                    .buttonStyle(.borderedProminent)
                    .disabled(password.isEmpty)

                Button("🔓 Расшифровать") { showDecrypt = true }
                    .buttonStyle(.bordered)
                    .disabled(password.isEmpty)

                Text("Пароль не сохраняется. Без него файл не восстановить.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Double Crypto")
            .sheet(isPresented: $showEncrypt) {
                EncryptView(password: password)
            }
            .sheet(isPresented: $showDecrypt) {
                DecryptView(password: password)
            }
        }
    }
}

#Preview {
    ContentView()
}
