import Foundation
import Testing
@testable import Core
@testable import Platform

@Suite("NotificationState")
struct NotificationStateTests {
    @Test func refusedDeliveryDoesNotMarkAnnounced() async throws {
        let store = CodableStore.inMemory()
        let repository = NotificationStateRepository(store: store)
        let deliverer = RecordingNotificationDeliverer(isAvailable: false)
        let quotaID = UUID()
        let event = NotificationEvent(
            kind: .limitReached,
            quotaID: quotaID,
            providerID: "cursor",
            title: "Cursor",
            body: "Used up.",
            condition: "limit:models"
        )
        let delivered = await deliverer.deliver([event])
        #expect(delivered.isEmpty)
        try await repository.record(delivered: delivered, visible: [event], at: Date())
        let already = try await repository.alreadyAnnounced()
        #expect(already.isEmpty)
    }

    @Test func clearedConditionCanNotifyAgain() async throws {
        let store = CodableStore.inMemory()
        let repository = NotificationStateRepository(store: store)
        let quotaID = UUID()
        let event = NotificationEvent(
            kind: .limitReached,
            quotaID: quotaID,
            providerID: "cursor",
            title: "Cursor",
            body: "Used up.",
            condition: "limit:models"
        )
        try await repository.record(delivered: [event], visible: [event], at: Date())
        var already = try await repository.alreadyAnnounced()
        #expect(already.count == 1)

        // Condition cleared: no longer visible.
        try await repository.record(delivered: [], visible: [], at: Date())
        already = try await repository.alreadyAnnounced()
        #expect(already.isEmpty)

        // Condition returns: not marked, so a subsequent delivery can record it.
        try await repository.record(delivered: [event], visible: [event], at: Date())
        already = try await repository.alreadyAnnounced()
        let key = NotificationPolicy.announcementKey(quotaID: quotaID, kind: .limitReached)
        #expect(already[key] == "limit:models")
    }
}
