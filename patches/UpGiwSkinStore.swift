import Foundation

public struct UpGiwCustomGift: Codable, Equatable, Hashable {
    public var id: String
    public var title: String
    public var slug: String
    public var number: Int32
    public var modelName: String
    public var backdropName: String
    public var patternName: String
    public var centerColor: Int32
    public var edgeColor: Int32
    public var patternColor: Int32
    public var textColor: Int32
    public var level: Int32
    public var copiedFrom: String?

    public init(
        id: String = UUID().uuidString,
        title: String,
        slug: String,
        number: Int32,
        modelName: String,
        backdropName: String,
        patternName: String,
        centerColor: Int32,
        edgeColor: Int32,
        patternColor: Int32,
        textColor: Int32,
        level: Int32 = 1,
        copiedFrom: String? = nil
    ) {
        self.id = id
        self.title = title
        self.slug = slug
        self.number = number
        self.modelName = modelName
        self.backdropName = backdropName
        self.patternName = patternName
        self.centerColor = centerColor
        self.edgeColor = edgeColor
        self.patternColor = patternColor
        self.textColor = textColor
        self.level = level
        self.copiedFrom = copiedFrom
    }
}

public struct UpGiwSkinProfile: Codable, Equatable {
    public var enabled: Bool
    public var customName: String
    public var customUsername: String
    public var customPhone: String
    public var majorVerified: Bool
    public var majorRank: String
    public var telegramVerified: Bool
    public var telegramPremium: Bool
    public var cardBackdropName: String
    public var cardColorHex: Int32
    public var cardPatternName: String
    public var gifts: [UpGiwCustomGift]

    public static var `default`: UpGiwSkinProfile {
        return UpGiwSkinProfile(
            enabled: true,
            customName: "",
            customUsername: "",
            customPhone: "+888 0888 8888",
            majorVerified: true,
            majorRank: "Major Verified ★",
            telegramVerified: true,
            telegramPremium: true,
            cardBackdropName: "Sapphire",
            cardColorHex: 0x3b6fd8,
            cardPatternName: "Grenade",
            gifts: [
                UpGiwCustomGift(
                    title: "Plush Pepe",
                    slug: "PlushPepe-1",
                    number: 1,
                    modelName: "Pepe La Rana",
                    backdropName: "Sapphire",
                    patternName: "Grenade",
                    centerColor: 0x5c9ce6,
                    edgeColor: 0x2b579a,
                    patternColor: 0x1b3a6b,
                    textColor: 0xd6e8ff,
                    level: 1
                )
            ]
        )
    }
}

public final class UpGiwSkinStore {
    public static let shared = UpGiwSkinStore()
    public static let didChangeNotification = Notification.Name("UpGiwSkinStoreDidChange")

    private let lock = NSLock()
    private let defaults = UserDefaults.standard

    public static let backdrops: [(name: String, center: Int32, edge: Int32, pattern: Int32, text: Int32)] = [
        ("Sapphire", 0x5c9ce6, 0x2b579a, 0x1b3a6b, 0xd6e8ff),
        ("Onyx Black", 0x3c4047, 0x15171b, 0x0b0c0e, 0xd0d4dc),
        ("Emerald", 0x43c583, 0x1d7047, 0x11492d, 0xcff8e2),
        ("Amber", 0xf2b544, 0xb86d16, 0x7a440a, 0xfff0cc),
        ("Ruby", 0xe55365, 0x8e1e30, 0x5c101d, 0xffd6dc),
        ("Amethyst", 0xa86cf0, 0x582c96, 0x381963, 0xebd9ff),
        ("Cobalt Blue", 0x4f7ef2, 0x1e3f9c, 0x122663, 0xd6e2ff),
        ("Midnight", 0x2b3f6b, 0x111a2e, 0x090e1a, 0xc2d4f8),
        ("Rose Gold", 0xe3948c, 0x994a46, 0x632b29, 0xffe0dd),
        ("Cyber Mint", 0x3ce0c4, 0x128274, 0x0a4d45, 0xccfff6)
    ]

    public static let giftModels: [(collection: String, models: [String])] = [
        ("Plush Pepe", ["Pepe La Rana", "Gucci Leap", "Louis Vuittoad", "Emerald Plush", "Steel Frog", "Midas Pepe", "Magnate", "Puppy", "Ninja Toad"]),
        ("Durov's Cap", ["Classic Black", "Sapphire", "Gold Edition", "Cyber", "Emerald", "Shadow"]),
        ("Precious Peach", ["Golden Peach", "Crystal", "Ruby", "Sapphire", "Emerald"]),
        ("Signet Ring", ["Royal Gold", "Obsidian", "Diamond", "Emerald", "Sapphire"]),
        ("Astral Shard", ["Nebula", "Void", "Solar", "Frost", "Plasma"]),
        ("Perfume Bottle", ["Noir", "Gold", "Rose", "Sapphire", "Velvet"])
    ]

    public static let patterns: [String] = [
        "Grenade", "Crown", "Diamond", "Major Star", "Heart", "Flame", "Lightning", "Skull", "Clover", "TON Crystal"
    ]

    private init() {}

    private func storageKey(for accountId: Int64) -> String {
        return "upgiw.native.skin.v1.\(accountId)"
    }

    public func profile(for accountId: Int64) -> UpGiwSkinProfile {
        self.lock.lock()
        defer { self.lock.unlock() }
        guard let data = self.defaults.data(forKey: self.storageKey(for: accountId)),
              let decoded = try? JSONDecoder().decode(UpGiwSkinProfile.self, from: data) else {
            return .default
        }
        return decoded
    }

    public func update(for accountId: Int64, _ transform: (inout UpGiwSkinProfile) -> Void) {
        self.lock.lock()
        var current: UpGiwSkinProfile
        if let data = self.defaults.data(forKey: self.storageKey(for: accountId)),
           let decoded = try? JSONDecoder().decode(UpGiwSkinProfile.self, from: data) {
            current = decoded
        } else {
            current = .default
        }
        transform(&current)
        if let encoded = try? JSONEncoder().encode(current) {
            self.defaults.set(encoded, forKey: self.storageKey(for: accountId))
        }
        self.lock.unlock()

        DispatchQueue.main.async {
            NotificationCenter.default.post(name: UpGiwSkinStore.didChangeNotification, object: accountId)
        }
    }

    public func generateRandom888Phone() -> String {
        let p1 = Int.random(in: 100...999)
        let p2 = Int.random(in: 1000...9999)
        return "+888 0\(p1) \(p2)"
    }

    @discardableResult
    public func craftGifts(accountId: Int64, firstId: String, secondId: String) -> UpGiwCustomGift? {
        var result: UpGiwCustomGift?
        self.update(for: accountId) { profile in
            guard let g1 = profile.gifts.first(where: { $0.id == firstId }),
                  let g2 = profile.gifts.first(where: { $0.id == secondId }),
                  firstId != secondId else {
                return
            }
            let nextLevel = max(g1.level, g2.level) + 1
            let col = UpGiwSkinStore.giftModels.randomElement() ?? ("Plush Pepe", ["Midas Pepe"])
            let model = col.models.randomElement() ?? "Midas Pepe"
            let bg = UpGiwSkinStore.backdrops.randomElement() ?? UpGiwSkinStore.backdrops[0]
            let pat = UpGiwSkinStore.patterns.randomElement() ?? "Major Star"
            let maxNum = profile.gifts.map(\.number).max() ?? 0
            let crafted = UpGiwCustomGift(
                title: col.collection,
                slug: "\(col.collection.replacingOccurrences(of: " ", with: ""))-\(maxNum + 1)",
                number: maxNum + 1,
                modelName: model,
                backdropName: bg.name,
                patternName: pat,
                centerColor: bg.center,
                edgeColor: bg.edge,
                patternColor: bg.pattern,
                textColor: bg.text,
                level: nextLevel
            )
            profile.gifts.removeAll { $0.id == firstId || $0.id == secondId }
            profile.gifts.insert(crafted, at: 0)
            result = crafted
        }
        return result
    }

    public func cloneGiftFromLink(accountId: Int64, link: String) -> UpGiwCustomGift? {
        let cleaned = link.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        let lastPart = cleaned.components(separatedBy: "/").last ?? cleaned
        let parts = lastPart.components(separatedBy: "-")
        let rawTitle = parts.first ?? "PlushPepe"
        let number = Int32(parts.last ?? "") ?? Int32.random(in: 1...9999)
        let matchedCol = UpGiwSkinStore.giftModels.first {
            $0.collection.lowercased().replacingOccurrences(of: " ", with: "") == rawTitle.lowercased().replacingOccurrences(of: " ", with: "")
        } ?? UpGiwSkinStore.giftModels[0]
        let bg = UpGiwSkinStore.backdrops[Int(abs(number)) % UpGiwSkinStore.backdrops.count]
        let model = matchedCol.models[Int(abs(number)) % matchedCol.models.count]
        let pat = UpGiwSkinStore.patterns[Int(abs(number)) % UpGiwSkinStore.patterns.count]
        let gift = UpGiwCustomGift(
            title: matchedCol.collection,
            slug: "\(rawTitle)-\(number)",
            number: number,
            modelName: model,
            backdropName: bg.name,
            patternName: pat,
            centerColor: bg.center,
            edgeColor: bg.edge,
            patternColor: bg.pattern,
            textColor: bg.text,
            level: 1,
            copiedFrom: cleaned
        )
        self.update(for: accountId) { profile in
            profile.gifts.insert(gift, at: 0)
        }
        return gift
    }
}
