import Foundation

public final class DoubleCrypto {
    private let level1: Level1Crypto
    private let level2 = Level2Obfuscator()
    private let prefix = "DCRY2:"
    private let password: String

    public init(password: String) {
        self.password = password
        self.level1 = Level1Crypto(password: password)
    }

    public func encryptFile(input: URL, output: URL, useLevel2: Bool) throws {
        let plain = try Data(contentsOf: input)
        let c = try level1.encrypt(plain, obfuscated: useLevel2)
        let json: [String: Any] = ["v": 2,
            "salt": c.salt.base64EncodedString(),
            "nonce": c.nonce.base64EncodedString(),
            "obf": useLevel2,
            "data": c.data.base64EncodedString()]
        var text = prefix + String(data: try JSONSerialization.data(withJSONObject: json), encoding: .utf8)!
        if useLevel2 { text = level2.obfuscate(text) }
        try text.write(to: output, atomically: true, encoding: .utf8)
    }

    public func decryptFile(input: URL, output: URL) throws {
        var text = try String(contentsOf: input, encoding: .utf8)
        if level2.isObfuscated(text) { text = level2.deobfuscate(text) }
        let plain: Data
        if text.hasPrefix(prefix) {
            plain = try decryptV2(text)
        } else {
            plain = try FernetLegacyDecoder.decrypt(fileContent: text, password: password)
        }
        try plain.write(to: output)
    }

    private func decryptV2(_ text: String) throws -> Data {
        let jsonData = String(text.dropFirst(prefix.count)).data(using: .utf8)!
        let json = try JSONSerialization.jsonObject(with: jsonData) as! [String: Any]
        let c = Level1Crypto.Container(
            salt: Data(base64Encoded: json["salt"] as! String)!,
            nonce: Data(base64Encoded: json["nonce"] as! String)!,
            data: Data(base64Encoded: json["data"] as! String)!,
            obfuscated: json["obf"] as? Bool ?? false)
        return try level1.decrypt(c)
    }
}
