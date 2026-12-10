import Foundation

public final class Level2Obfuscator {
    private let forward: [Character: String]
    private let reverse: [String: Character]
    private let ancientChars: Set<String>
    public init() {
        let url = Bundle.module.url(forResource: "symbol_map", withExtension: "json")!
        let data = try! Data(contentsOf: url)
        let json = try! JSONSerialization.jsonObject(with: data) as! [String: String]
        var fwd = [Character: String](); var rev = [String: Character]()
        for (k, v) in json { if let ch = k.first { fwd[ch] = v; if rev[v] == nil { rev[v] = ch } } }
        self.forward = fwd; self.reverse = rev; self.ancientChars = Set(fwd.values)
    }
    public func obfuscate(_ t: String) -> String { t.map { forward[$0] ?? String($0) }.joined() }
    public func deobfuscate(_ t: String) -> String {
        var r = ""; var i = t.startIndex
        while i < t.endIndex {
            let cp = t.unicodeScalars[i...].first!; let s = String(cp)
            r += reverse[s].map(String.init) ?? s
            i = t.unicodeScalars.index(after: i)
        }
        return r
    }
    public func isObfuscated(_ t: String) -> Bool { ancientChars.contains { t.contains($0) } }
}
