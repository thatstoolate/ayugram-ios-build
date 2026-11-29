import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import ItemListUI
import AccountContext

private enum AyuGramMessageHistoryEntryKind: Equatable {
    case header(String)
    case message(String)
    case info(String)
}

private struct AyuGramMessageHistoryEntry: ItemListNodeEntry {
    let id: Int32
    let kind: AyuGramMessageHistoryEntryKind

    var stableId: Int32 { return self.id }
    var section: Int32 { return 0 }

    static func ==(lhs: AyuGramMessageHistoryEntry, rhs: AyuGramMessageHistoryEntry) -> Bool {
        return lhs.id == rhs.id && lhs.kind == rhs.kind
    }

    static func <(lhs: AyuGramMessageHistoryEntry, rhs: AyuGramMessageHistoryEntry) -> Bool {
        return lhs.id < rhs.id
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        switch self.kind {
        case let .header(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .message(text), let .info(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func ayuGramMessageHistoryEntries(presentationData: PresentationData, history: AyuGramMessageHistory) -> [AyuGramMessageHistoryEntry] {
    let isRussian = presentationData.strings.baseLanguageCode == "ru"
    let title = isRussian ? "ИСТОРИЯ СООБЩЕНИЙ" : "MESSAGE HISTORY"
    var entries: [AyuGramMessageHistoryEntry] = [
        AyuGramMessageHistoryEntry(id: 0, kind: .header(title))
    ]

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: isRussian ? "ru_RU" : "en_US")
    formatter.dateStyle = .short
    formatter.timeStyle = .short

    for (index, record) in history.records.enumerated() {
        let kind = record.kind == .edited
            ? (isRussian ? "Изменено" : "Edited")
            : (isRussian ? "Удалено" : "Deleted")
        let date = formatter.string(from: Date(timeIntervalSince1970: TimeInterval(record.savedAt)))
        let messageText = record.text.isEmpty
            ? (isRussian ? "[сообщение без текста]" : "[message without text]")
            : record.text
        let mediaNote = record.hasMedia
            ? (isRussian ? "\n[вложения не сохраняются]" : "\n[attachments are not archived]")
            : ""
        let text = "\(kind) · \(date) · ID \(record.messageId)\n\(messageText)\(mediaNote)"
        entries.append(AyuGramMessageHistoryEntry(id: Int32(index + 1), kind: .message(text)))
    }

    if history.records.isEmpty {
        entries.append(AyuGramMessageHistoryEntry(id: 1, kind: .info(isRussian ? "История пока пуста. Включи сохранение изменений или удалений в настройках AyuGram." : "No history yet. Enable edited or deleted message saving in AyuGram settings.")))
    }

    return entries
}

public func ayuGramMessageHistoryController(context: AccountContext) -> ViewController {
    let signal = combineLatest(
        context.sharedContext.presentationData,
        context.account.postbox.preferencesView(keys: [AyuGramMessageHistory.preferencesKey])
    )
    |> deliverOnMainQueue
    |> map { presentationData, preferencesView -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let history = preferencesView.values[AyuGramMessageHistory.preferencesKey]?.get(AyuGramMessageHistory.self) ?? AyuGramMessageHistory()
        let controllerState = ItemListControllerState(
            presentationData: ItemListPresentationData(presentationData),
            title: .text(presentationData.strings.baseLanguageCode == "ru" ? "История сообщений" : "Message history"),
            leftNavigationButton: nil,
            rightNavigationButton: nil,
            backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back)
        )
        let listState = ItemListNodeState(
            presentationData: ItemListPresentationData(presentationData),
            entries: ayuGramMessageHistoryEntries(presentationData: presentationData, history: history),
            style: .blocks,
            animateChanges: true
        )
        return (controllerState, (listState, ()))
    }

    return ItemListController(context: context, state: signal)
}

[executed on device: IVAN_DESKTOP (b6f3b670-c911-48e0-9a64-ee0d82ca0c11)]