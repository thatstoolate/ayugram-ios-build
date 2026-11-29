import Foundation
import Postbox

public struct AyuGramMessageHistoryRecord: Codable, Equatable {
    public enum Kind: String, Codable, Equatable {
        case edited
        case deleted
    }

    public let peerId: Int64
    public let messageId: Int32
    public let namespace: Int32
    public let messageTimestamp: Int32
    public let savedAt: Int32
    public let text: String
    public let hasMedia: Bool
    public let kind: Kind

    public init(message: Message, kind: Kind, savedAt: Int32) {
        self.peerId = message.id.peerId.toInt64()
        self.messageId = message.id.id
        self.namespace = message.id.namespace
        self.messageTimestamp = message.timestamp
        self.savedAt = savedAt
        self.text = String(message.text.prefix(4096))
        self.hasMedia = !message.media.isEmpty
        self.kind = kind
    }
}

public struct AyuGramMessageHistory: Codable, Equatable {
    public static let preferencesKey = applicationSpecificPreferencesKey(28)
    public static let maximumRecords = 1000

    public private(set) var records: [AyuGramMessageHistoryRecord]

    public init(records: [AyuGramMessageHistoryRecord] = []) {
        self.records = Array(records.suffix(Self.maximumRecords))
    }

    mutating func append(_ record: AyuGramMessageHistoryRecord) {
        self.records.append(record)
        if self.records.count > Self.maximumRecords {
            self.records.removeFirst(self.records.count - Self.maximumRecords)
        }
    }
}

func recordAyuGramMessageHistory(transaction: Transaction, message: Message, kind: AyuGramMessageHistoryRecord.Kind) {
    let settings = transaction.getPreferencesEntry(key: AyuGramSettings.preferencesKey)?.get(AyuGramSettings.self) ?? AyuGramSettings.defaultSettings
    switch kind {
    case .edited:
        guard settings.saveEditedMessages else {
            return
        }
    case .deleted:
        guard settings.saveDeletedMessages else {
            return
        }
    }

    let record = AyuGramMessageHistoryRecord(message: message, kind: kind, savedAt: Int32(Date().timeIntervalSince1970))
    transaction.updatePreferencesEntry(key: AyuGramMessageHistory.preferencesKey, { entry in
        var history = entry?.get(AyuGramMessageHistory.self) ?? AyuGramMessageHistory()
        history.append(record)
        return PreferencesEntry(history)
    })
}

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]