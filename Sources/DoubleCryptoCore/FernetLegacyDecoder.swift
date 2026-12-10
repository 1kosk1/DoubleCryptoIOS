import Foundation
import CryptoKit
import CommonCrypto

public final class FernetLegacyDecoder {
    public enum LegacyError: Error { case badFormat, hmacMismatch, decryptFailed }
    public static func decrypt(fileContent: String, password: String) throws -> Data {
        let salt = "salt_1234567890".data(using: .utf8)!
        let rawKey = try pbkdf2(password: password, salt: salt, iterations: 100_000)
        let keyB64 = String(data: rawKey.base64URLEncoded(), encoding: .utf8)!
        guard let fernetKey = Data(base64URL: keyB64), fernetKey.count == 32 else {
            throw LegacyError.badFormat
        }
        guard let token = Data(base64URL: fileContent),
              token.count > 57 else { throw LegacyError.badFormat }
        let signingKey = fernetKey[0..<16]
        let cryptoKey  = fernetKey[16..<32]
        let iv         = token[9..<25]
        let ciphertext = token[25..<(token.count - 32)]
        let hmacExpected = token[(token.count - 32)...]
        let hmacData = token[0..<(token.count - 32)]
        let hmacComputed = HMAC<SHA256>.authenticationCode(
            for: hmacData, using: SymmetricKey(data: signingKey))
        guard Data(hmacComputed) == hmacExpected else {
            throw LegacyError.hmacMismatch
        }
        let compressed = try aesCBCDecrypt(data: ciphertext, key: cryptoKey, iv: iv)
        return try (compressed as NSData).decompressed(using: .zlib) as Data
    }

    private static func pbkdf2(password: String, salt: Data, iterations: UInt32) throws -> Data {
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
        guard status == kCCSuccess else { throw LegacyError.badFormat }
        return derived
    }

    private static func aesCBCDecrypt(data: Data, key: Data, iv: Data) throws -> Data {
        var outLength = 0
        var out = Data(count: data.count + kCCBlockSizeAES128)
        let status = out.withUnsafeMutableBytes { outBuf in
            data.withUnsafeBytes { dataBuf in
                key.withUnsafeBytes { keyBuf in
                    iv.withUnsafeBytes { ivBuf in
                        CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionPKCS7Padding),
                            keyBuf.baseAddress, key.count,
                            ivBuf.baseAddress,
                            dataBuf.baseAddress, data.count,
                            outBuf.baseAddress, out.count, &outLength)
                    }
                }
            }
        }
        guard status == kCCSuccess else { throw LegacyError.decryptFailed }
        out.removeSubrange(outLength..<out.count)
        return out
    }
}
