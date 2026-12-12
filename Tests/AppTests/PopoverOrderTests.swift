import Foundation
import Testing
@testable import App

@Suite("Popover order")
struct PopoverOrderTests {
    @Test("Saved order keeps available items and appends new ones")
    func savedOrder() {
        #expect(PopoverOrder.arranged(["5h", "week", "quota"], accordingTo: ["quota", "gone", "quota", "5h"]) == [
            "quota",
            "5h",
            "week",
        ])
    }

    @Test("Moving items works in either direction and ignores missing items")
    func move() {
        let ids = ["5h", "week", "quota"]
        #expect(PopoverOrder.moving("5h", to: "quota", in: ids) == ["week", "quota", "5h"])
        #expect(PopoverOrder.moving("quota", to: "5h", in: ids) == ["quota", "5h", "week"])
        #expect(PopoverOrder.moving("missing", to: "5h", in: ids) == ids)
    }

    @Test("A partially visible integration is a drop target before its midpoint")
    func partiallyVisibleIntegration() {
        let frames = [PopoverReorder.frameID(id: "second", scope: nil): CGRect(x: 0, y: 200, width: 300, height: 600)]
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 220), dragging: "first", scope: nil,
            ids: ["first", "second"], frames: frames
        ) == "second")
    }

    @Test("A swapped card does not move back under a stationary or continuing drag")
    func swappedCardDoesNotBounce() {
        let frames = [PopoverReorder.frameID(id: "second", scope: nil): CGRect(x: 0, y: 0, width: 300, height: 600)]
        let order = ["second", "first"]
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 220), previousY: 220, dragging: "first", scope: nil,
            ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 225), previousY: 220, dragging: "first", scope: nil,
            ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 215), previousY: 220, lastSwap: ("second", 220),
            dragging: "first", scope: nil, ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 205), previousY: 215, lastSwap: ("second", 220), dragging: "first", scope: nil,
            ids: order, frames: frames
        ) == "second")
    }

    @Test("A small reverse after continuing into a displaced card stays put until the threshold")
    func smallReversalAfterContinuingIntoDisplacedCard() {
        let frames = [PopoverReorder.frameID(id: "second", scope: nil): CGRect(x: 0, y: 0, width: 300, height: 600)]
        let order = ["second", "first"]
        let lastSwap: (id: String, y: CGFloat) = ("second", 220)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 250), previousY: 240, lastSwap: lastSwap,
            dragging: "first", scope: nil, ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 245), previousY: 250, lastSwap: lastSwap,
            dragging: "first", scope: nil, ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 210), previousY: 245, lastSwap: lastSwap,
            dragging: "first", scope: nil, ids: order, frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 205), previousY: 210, lastSwap: lastSwap,
            dragging: "first", scope: nil, ids: order, frames: frames
        ) == "second")
    }

    @Test("Rows still require crossing the target midpoint")
    func rowMidpoint() {
        let frames = [PopoverReorder.frameID(id: "second", scope: "account"): CGRect(
            x: 0,
            y: 100,
            width: 300,
            height: 100
        )]
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 110), dragging: "first", scope: "account",
            ids: ["first", "second"], frames: frames
        ) == nil)
        #expect(PopoverReorder.hitTarget(
            at: CGPoint(x: 100, y: 160), dragging: "first", scope: "account",
            ids: ["first", "second"], frames: frames
        ) == "second")
    }

    @Test("Integration accounts have independent saved orders")
    func accountKeys() {
        #expect(PopoverOrder.key(integrationID: "claude", account: "one") != PopoverOrder.key(
            integrationID: "claude",
            account: "two"
        ))
    }
}
