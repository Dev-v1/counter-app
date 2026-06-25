import Foundation
#if canImport(SwiftUI)
import SwiftUI
#else
public protocol ObservableObject: AnyObject {}
@propertyWrapper public struct Published<Value> {
    public var wrappedValue: Value
    public init(wrappedValue: Value) { self.wrappedValue = wrappedValue }
}
public struct Color: Equatable, Sendable {
    public let name: String
    public let alpha: Double
    public init(_ name: String, alpha: Double = 1) { self.name = name; self.alpha = alpha }
    public func opacity(_ value: Double) -> Color { Color(name, alpha: value) }
    public static let pink = Color("pink"), orange = Color("orange"), teal = Color("teal"), green = Color("green"), blue = Color("blue"), cyan = Color("cyan"), indigo = Color("indigo"), red = Color("red"), yellow = Color("yellow"), mint = Color("mint"), white = Color("white"), brown = Color("brown"), gray = Color("gray"), black = Color("black")
}
#endif

public struct GradientTheme: Identifiable, Equatable, Sendable {
    public let id: Int
    public let colors: [Color]

    public static let all: [GradientTheme] = [
        .init(id: 0, colors: [.pink, .orange.opacity(0.55)]),
        .init(id: 1, colors: [.teal, .green.opacity(0.6)]),
        .init(id: 2, colors: [.blue, .cyan]),
        .init(id: 3, colors: [.indigo, .pink.opacity(0.75)]),
        .init(id: 4, colors: [.red, .pink.opacity(0.6)]),
        .init(id: 5, colors: [.red, .orange.opacity(0.55)]),
        .init(id: 6, colors: [.yellow, .orange.opacity(0.25)]),
        .init(id: 7, colors: [.green, .mint.opacity(0.45)]),
        .init(id: 8, colors: [.teal, .mint.opacity(0.55)]),
        .init(id: 9, colors: [.cyan, .blue.opacity(0.35)]),
        .init(id: 10, colors: [.blue, .cyan.opacity(0.35)]),
        .init(id: 11, colors: [.pink, .pink.opacity(0.25)]),
        .init(id: 12, colors: [.orange.opacity(0.45), .white.opacity(0.8)]),
        .init(id: 13, colors: [.brown.opacity(0.7), .orange.opacity(0.2)]),
        .init(id: 14, colors: [.gray, .white.opacity(0.4)]),
        .init(id: 15, colors: [.black.opacity(0.75), .gray])
    ]
}

public struct HistoryEvent: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let delta: Int
    public let valueAfterChange: Int
}

public struct Counter: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var value: Int
    public var step: Int
    public var themeID: Int
    public var soundEnabled: Bool
    public var vibrationEnabled: Bool
    public var historyEnabled: Bool
    public var leftHandedLayout: Bool
    public var history: [HistoryEvent]

    public init(index: Int) {
        self.id = UUID()
        self.title = "Counter \(index)"
        self.value = 0
        self.step = 1
        self.themeID = (index + 3) % GradientTheme.all.count
        self.soundEnabled = true
        self.vibrationEnabled = false
        self.historyEnabled = false
        self.leftHandedLayout = false
        self.history = []
    }
}

@MainActor
public final class CounterStore: ObservableObject {
    @Published public var counters: [Counter]
    @Published public var selectedIndex: Int

    public init(counterCount: Int = 12) {
        self.counters = (1...counterCount).map(Counter.init(index:))
        self.selectedIndex = 0
    }

    public var selectedCounter: Counter { counters[selectedIndex] }

    public func increment(_ index: Int) { change(index, by: max(1, counters[index].step)) }
    public func decrement(_ index: Int) { change(index, by: -max(1, counters[index].step)) }
    public func reset(_ index: Int) { counters[index].value = 0 }
    public func resetAll() { counters.indices.forEach { counters[$0].value = 0 } }

    public func change(_ index: Int, by delta: Int) {
        counters[index].value += delta
        if counters[index].historyEnabled {
            counters[index].history.append(.init(id: UUID(), date: Date(), delta: delta, valueAfterChange: counters[index].value))
        }
    }
}
