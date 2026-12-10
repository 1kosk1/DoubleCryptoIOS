import XCTest
@testable import DoubleCryptoCore

final class DoubleCryptoCoreTests: XCTestCase {

    func testRoundTripWithObfuscation() throws {
        let tmp = FileManager.default.temporaryDirectory
        let i = tmp.appendingPathComponent("in.txt")
        let e = tmp.appendingPathComponent("enc.txt")
        let d = tmp.appendingPathComponent("dec.txt")
        let original = "Привет, мир! Hello 123 +/="
        try original.write(to: i, atomically: true, encoding: .utf8)
        let c = DoubleCrypto(password: "test-pass")
        try c.encryptFile(input: i, output: e, useLevel2: true)
        try c.decryptFile(input: e, output: d)
        XCTAssertEqual(try String(contentsOf: d, encoding: .utf8), original)
    }

    func testRoundTripWithoutObfuscation() throws {
        let tmp = FileManager.default.temporaryDirectory
        let i = tmp.appendingPathComponent("in2.txt")
        let e = tmp.appendingPathComponent("enc2.txt")
        let d = tmp.appendingPathComponent("dec2.txt")
        let original = "binary and unicode"
        try original.write(to: i, atomically: true, encoding: .utf8)
        let c = DoubleCrypto(password: "p")
        try c.encryptFile(input: i, output: e, useLevel2: false)
        try c.decryptFile(input: e, output: d)
        XCTAssertEqual(try String(contentsOf: d, encoding: .utf8), original)
    }

    func testWrongPasswordFails() throws {
        let tmp = FileManager.default.temporaryDirectory
        let i = tmp.appendingPathComponent("wp_in.txt")
        let e = tmp.appendingPathComponent("wp_enc.txt")
        let d = tmp.appendingPathComponent("wp_dec.txt")
        try "secret".write(to: i, atomically: true, encoding: .utf8)
        let good = DoubleCrypto(password: "correct")
        try good.encryptFile(input: i, output: e, useLevel2: false)
        let bad = DoubleCrypto(password: "wrong")
        XCTAssertThrowsError(try bad.decryptFile(input: e, output: d))
    }
}
