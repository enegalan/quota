import Core
import Foundation
import Testing
@testable import App

@Suite("Quota excluded days")
@MainActor
struct QuotaExcludedDaysTests {
    @Test("Excluded days persist on the quota")
    func excludedDaysPersist() async throws {
        let model = QuotaCreationFixture.model()
        _ = await model.createQuota(
            named: "Work",
            providerID: QuotaCreationFixture.providerID,
            bucketID: nil,
            period: nil,
            policy: .even
        )
        let id = try #require(model.presentations.first?.id)
        let excluded = try LocalDate(year: 2026, month: 3, day: 20)

        await model.updateExcludedDates(quotaID: id, dates: [excluded])

        #expect(model.presentations.first?.summary.quota.excludedDates == [excluded])
    }
}
