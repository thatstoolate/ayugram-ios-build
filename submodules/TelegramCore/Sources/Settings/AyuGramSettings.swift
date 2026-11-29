import Foundation
import Postbox
import SwiftSignalKit

public enum AyuGramSettingKey: String, CaseIterable, Equatable {
    case hideOnlineStatus
    case hideReadReceipts
    case hideTypingStatus
    case hideUploadStatus
    case saveEditedMessages
    case saveDeletedMessages
    case filterBots
    case filterGroups
    case filterChannels
    case filterUnread
    case showMessageLabels
}

public struct AyuGramSettings: Codable, Equatable {
    public static let preferencesKey = applicationSpecificPreferencesKey(27)

    public var hideOnlineStatus: Bool
    public var hideReadReceipts: Bool
    public var hideTypingStatus: Bool
    public var hideUploadStatus: Bool
    public var saveEditedMessages: Bool
    public var saveDeletedMessages: Bool
    public var filterBots: Bool
    public var filterGroups: Bool
    public var filterChannels: Bool
    public var filterUnread: Bool
    public var showMessageLabels: Bool

    public static var defaultSettings: AyuGramSettings {
        return AyuGramSettings(
            hideOnlineStatus: false, hideReadReceipts: false, hideTypingStatus: false,
            hideUploadStatus: false, saveEditedMessages: false, saveDeletedMessages: false,
            filterBots: false, filterGroups: false, filterChannels: false,
            filterUnread: false, showMessageLabels: false
        )
    }

    public init(
        hideOnlineStatus: Bool, hideReadReceipts: Bool, hideTypingStatus: Bool,
        hideUploadStatus: Bool, saveEditedMessages: Bool, saveDeletedMessages: Bool,
        filterBots: Bool, filterGroups: Bool, filterChannels: Bool,
        filterUnread: Bool, showMessageLabels: Bool
    ) {
        self.hideOnlineStatus = hideOnlineStatus
        self.hideReadReceipts = hideReadReceipts
        self.hideTypingStatus = hideTypingStatus
        self.hideUploadStatus = hideUploadStatus
        self.saveEditedMessages = saveEditedMessages
        self.saveDeletedMessages = saveDeletedMessages
        self.filterBots = filterBots
        self.filterGroups = filterGroups
        self.filterChannels = filterChannels
        self.filterUnread = filterUnread
        self.showMessageLabels = showMessageLabels
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: StringCodingKey.self)
        self.hideOnlineStatus = try c.decodeIfPresent(Bool.self, forKey: "hideOnlineStatus") ?? false
        self.hideReadReceipts = try c.decodeIfPresent(Bool.self, forKey: "hideReadReceipts") ?? false
        self.hideTypingStatus = try c.decodeIfPresent(Bool.self, forKey: "hideTypingStatus") ?? false
        self.hideUploadStatus = try c.decodeIfPresent(Bool.self, forKey: "hideUploadStatus") ?? false
        self.saveEditedMessages = try c.decodeIfPresent(Bool.self, forKey: "saveEditedMessages") ?? false
        self.saveDeletedMessages = try c.decodeIfPresent(Bool.self, forKey: "saveDeletedMessages") ?? false
        self.filterBots = try c.decodeIfPresent(Bool.self, forKey: "filterBots") ?? false
        self.filterGroups = try c.decodeIfPresent(Bool.self, forKey: "filterGroups") ?? false
        self.filterChannels = try c.decodeIfPresent(Bool.self, forKey: "filterChannels") ?? false
        self.filterUnread = try c.decodeIfPresent(Bool.self, forKey: "filterUnread") ?? false
        self.showMessageLabels = try c.decodeIfPresent(Bool.self, forKey: "showMessageLabels") ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: StringCodingKey.self)
        try c.encode(self.hideOnlineStatus, forKey: "hideOnlineStatus")
        try c.encode(self.hideReadReceipts, forKey: "hideReadReceipts")
        try c.encode(self.hideTypingStatus, forKey: "hideTypingStatus")
        try c.encode(self.hideUploadStatus, forKey: "hideUploadStatus")
        try c.encode(self.saveEditedMessages, forKey: "saveEditedMessages")
        try c.encode(self.saveDeletedMessages, forKey: "saveDeletedMessages")
        try c.encode(self.filterBots, forKey: "filterBots")
        try c.encode(self.filterGroups, forKey: "filterGroups")
        try c.encode(self.filterChannels, forKey: "filterChannels")
        try c.encode(self.filterUnread, forKey: "filterUnread")
        try c.encode(self.showMessageLabels, forKey: "showMessageLabels")
    }

    public func withUpdated(_ key: AyuGramSettingKey, value: Bool) -> AyuGramSettings {
        var result = self
        switch key {
        case .hideOnlineStatus: result.hideOnlineStatus = value
        case .hideReadReceipts: result.hideReadReceipts = value
        case .hideTypingStatus: result.hideTypingStatus = value
        case .hideUploadStatus: result.hideUploadStatus = value
        case .saveEditedMessages: result.saveEditedMessages = value
        case .saveDeletedMessages: result.saveDeletedMessages = value
        case .filterBots: result.filterBots = value
        case .filterGroups: result.filterGroups = value
        case .filterChannels: result.filterChannels = value
        case .filterUnread: result.filterUnread = value
        case .showMessageLabels: result.showMessageLabels = value
        }
        return result
    }
}

public func updateAyuGramSettingsInteractively(
    postbox: Postbox,
    _ f: @escaping (AyuGramSettings) -> AyuGramSettings
) -> Signal<Void, NoError> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: AyuGramSettings.preferencesKey, { entry in
            let current = entry?.get(AyuGramSettings.self) ?? AyuGramSettings.defaultSettings
            return PreferencesEntry(f(current))
        })
    }
}

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]