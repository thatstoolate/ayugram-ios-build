import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import TelegramUIPreferences
import ItemListUI
import AccountContext

private final class AyuGramSettingsControllerArguments {
    let update: (AyuGramSettingKey, Bool) -> Void
    let openHistory: () -> Void
    init(update: @escaping (AyuGramSettingKey, Bool) -> Void, openHistory: @escaping () -> Void) {
        self.update = update
        self.openHistory = openHistory
    }
}

private enum AyuGramSettingsSection: Int32 {
    case ghost
    case history
    case filters
    case interface
    case info
}

private enum AyuGramSettingsEntryKind: Equatable {
    case header(String)
    case toggle(String, Bool, AyuGramSettingKey)
    case disclosure(String)
    case info(String)
}

private struct AyuGramSettingsEntry: ItemListNodeEntry {
    let id: Int32
    let section: Int32
    let kind: AyuGramSettingsEntryKind

    var stableId: Int32 { return self.id }

    static func ==(lhs: AyuGramSettingsEntry, rhs: AyuGramSettingsEntry) -> Bool {
        return lhs.id == rhs.id && lhs.section == rhs.section && lhs.kind == rhs.kind
    }

    static func <(lhs: AyuGramSettingsEntry, rhs: AyuGramSettingsEntry) -> Bool {
        return lhs.id < rhs.id
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! AyuGramSettingsControllerArguments
        switch self.kind {
        case let .header(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .toggle(title, value, key):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, enableInteractiveChanges: true, enabled: true, sectionId: self.section, style: .blocks, updated: { value in
                arguments.update(key, value)
            })
        case let .disclosure(title):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: "", sectionId: self.section, style: .blocks, action: {
                arguments.openHistory()
            })
        case let .info(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func ayuGramSettingsEntries(presentationData: PresentationData, settings: AyuGramSettings) -> [AyuGramSettingsEntry] {
    let isRussian = presentationData.strings.baseLanguageCode == "ru"
    let text: (String, String) -> String = { russian, english in isRussian ? russian : english }
    var entries: [AyuGramSettingsEntry] = []

    entries.append(AyuGramSettingsEntry(id: 0, section: AyuGramSettingsSection.ghost.rawValue, kind: .header(text("РЕЖИМ ПРИЗРАКА", "GHOST MODE"))))
    entries.append(AyuGramSettingsEntry(id: 1, section: AyuGramSettingsSection.ghost.rawValue, kind: .toggle(text("Скрывать онлайн", "Hide online status"), settings.hideOnlineStatus, .hideOnlineStatus)))
    entries.append(AyuGramSettingsEntry(id: 2, section: AyuGramSettingsSection.ghost.rawValue, kind: .toggle(text("Не отправлять отметки о прочтении", "Hide read receipts"), settings.hideReadReceipts, .hideReadReceipts)))
    entries.append(AyuGramSettingsEntry(id: 3, section: AyuGramSettingsSection.ghost.rawValue, kind: .toggle(text("Скрывать набор текста", "Hide typing status"), settings.hideTypingStatus, .hideTypingStatus)))
    entries.append(AyuGramSettingsEntry(id: 4, section: AyuGramSettingsSection.ghost.rawValue, kind: .toggle(text("Скрывать загрузку медиа", "Hide upload status"), settings.hideUploadStatus, .hideUploadStatus)))

    entries.append(AyuGramSettingsEntry(id: 10, section: AyuGramSettingsSection.history.rawValue, kind: .header(text("ИСТОРИЯ СООБЩЕНИЙ", "MESSAGE HISTORY"))))
    entries.append(AyuGramSettingsEntry(id: 11, section: AyuGramSettingsSection.history.rawValue, kind: .toggle(text("Сохранять изменённые сообщения", "Save edited messages"), settings.saveEditedMessages, .saveEditedMessages)))
    entries.append(AyuGramSettingsEntry(id: 12, section: AyuGramSettingsSection.history.rawValue, kind: .toggle(text("Сохранять удалённые сообщения", "Save deleted messages"), settings.saveDeletedMessages, .saveDeletedMessages)))
    entries.append(AyuGramSettingsEntry(id: 13, section: AyuGramSettingsSection.history.rawValue, kind: .disclosure(text("Открыть историю сообщений", "Open message history"))))

    entries.append(AyuGramSettingsEntry(id: 20, section: AyuGramSettingsSection.filters.rawValue, kind: .header(text("ФИЛЬТРЫ", "FILTERS"))))
    entries.append(AyuGramSettingsEntry(id: 21, section: AyuGramSettingsSection.filters.rawValue, kind: .toggle(text("Фильтровать ботов", "Filter bots"), settings.filterBots, .filterBots)))
    entries.append(AyuGramSettingsEntry(id: 22, section: AyuGramSettingsSection.filters.rawValue, kind: .toggle(text("Фильтровать группы", "Filter groups"), settings.filterGroups, .filterGroups)))
    entries.append(AyuGramSettingsEntry(id: 23, section: AyuGramSettingsSection.filters.rawValue, kind: .toggle(text("Фильтровать каналы", "Filter channels"), settings.filterChannels, .filterChannels)))
    entries.append(AyuGramSettingsEntry(id: 24, section: AyuGramSettingsSection.filters.rawValue, kind: .toggle(text("Фильтровать непрочитанные", "Filter unread chats"), settings.filterUnread, .filterUnread)))

    entries.append(AyuGramSettingsEntry(id: 30, section: AyuGramSettingsSection.interface.rawValue, kind: .header(text("ИНТЕРФЕЙС", "INTERFACE"))))
    entries.append(AyuGramSettingsEntry(id: 31, section: AyuGramSettingsSection.interface.rawValue, kind: .toggle(text("Показывать метки сообщений", "Show message labels"), settings.showMessageLabels, .showMessageLabels)))

    entries.append(AyuGramSettingsEntry(id: 40, section: AyuGramSettingsSection.info.rawValue, kind: .info(text("Настройки хранятся отдельно для каждого аккаунта. Ghost Mode подключён в сетевом слое; история сохраняет текст изменений и удалений. Вложения пока не архивируются, фильтры и метки ещё в работе.", "Preferences are stored per account. Ghost Mode is wired into the network layer; history stores edited and deleted message text. Attachments are not archived yet, and filters and labels are still in progress."))))

    return entries
}

public func ayuGramSettingsController(context: AccountContext, openHistory: @escaping () -> Void) -> ViewController {
    let arguments = AyuGramSettingsControllerArguments(update: { key, value in
        let _ = updateAyuGramSettingsInteractively(postbox: context.account.postbox, { settings in
            return settings.withUpdated(key, value: value)
        }).start()
    }, openHistory: openHistory)

    let signal = combineLatest(
        context.sharedContext.presentationData,
        context.account.postbox.preferencesView(keys: [AyuGramSettings.preferencesKey])
    )
    |> deliverOnMainQueue
    |> map { presentationData, preferencesView -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let settings = preferencesView.values[AyuGramSettings.preferencesKey]?.get(AyuGramSettings.self) ?? AyuGramSettings.defaultSettings
        let controllerState = ItemListControllerState(
            presentationData: ItemListPresentationData(presentationData),
            title: .text("AyuGram"),
            leftNavigationButton: nil,
            rightNavigationButton: nil,
            backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back)
        )
        let listState = ItemListNodeState(
            presentationData: ItemListPresentationData(presentationData),
            entries: ayuGramSettingsEntries(presentationData: presentationData, settings: settings),
            style: .blocks,
            animateChanges: true
        )
        return (controllerState, (listState, arguments))
    }

    return ItemListController(context: context, state: signal)
}

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]