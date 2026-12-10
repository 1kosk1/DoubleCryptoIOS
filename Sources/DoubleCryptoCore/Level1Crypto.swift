import Foundation
import CryptoKit
import CommonCrypto

public enum CryptoError: Error { case kdfFailed, badFormat, decryptFailed, notContainerV2 }

public final class Level1Crypto {
    private let password: String
    private let iterations: UInt32 = 600_000
    public struct Container {
        public let salt: Data, nonce: Data, data: Data
        public let obfuscated: Bool
        public init(salt: Data, nonce: Data, data: Data, obfuscated: Bool) {
            self.salt = salt; self.nonce = nonce; self.data = data; self.obfuscated = obfuscated
        }
    }
    public init(password: String) { self.password = password }
    public func encrypt(_ plain: Data, obfuscated: Bool) throws -> Container {
        let salt = Data.secureRandom(ofSize: 16)
        let nonceData = Data.secureRandom(ofSize: 12)
        let keyData = try deriveKey(salt: salt)
        let compressed = try (plain as NSData).compressed(using: .zlib) as Data
        let key = SymmetricKey(data: keyData)
        let nonce = try AES.GCM.Nonce(data: nonceData)
        let sealed = try AES.GCM.seal(compressed, using: key, nonce: nonce)
        return Container(salt: salt, nonce: nonceData, data: sealed.combined!, obfuscated: obfuscated)
    }
    public func decrypt(_ c: Container) throws -> Data {
        let keyData = try deriveKey(salt: c.salt)
        let box = try AES.GCM.SealedBox(combined: c.data)
        let compressed = try AES.GCM.open(box, using: SymmetricKey(data: keyData))
        return try (compressed as NSData).decompressed(using: .zlib) as Data
    }
    private func deriveKey(salt: Data) throws -> Data {
        var derived = Data(count: 32)
        let pw = Array(password.utf8)
        let status = derived.withUnsafeMutableBytes { out in
            salt.withUnsafeBytes { s in
                CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), pw, pw.count,
                    s.bindMemory(to: UInt8.self).baseAddress, salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), iterations,
                    out.bindMemory(to: UInt8.self).baseAddress, 32)
            }
        }
        guard status == kCCSuccess else { throw CryptoError.kdfFailed }
        return derived
    }
}
extension Data {
    public static func secureRandom(ofSize size: Int) -> Data {
        var b = [UInt8](repeating: 0, count: size)
        _ = SecRandomCopyBytes(kSecRandomDefault, size, &b)
        return Data(b)
    }
}
