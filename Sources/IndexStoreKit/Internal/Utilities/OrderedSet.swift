//
//  OrderedSet.swift
//  IndexStoreKit
//
//  Copyright (c) CheekyGhost Labs 2026. All Rights Reserved.
//

/// Element that can be stored in an ``OrderedSet``, uniqued by its ``orderedSetKey``.
protocol OrderedSetElement {
    associatedtype Key: Hashable

    /// The key used to determine uniqueness within an ``OrderedSet``.
    var orderedSetKey: Key { get }
}

/// Minimal ordered collection of unique elements, preserving insertion order.
///
/// Replaces the `OrderedSet` previously provided by `swift-tools-support-core`. Uniqueness is determined by the
/// element's ``OrderedSetElement/orderedSetKey`` rather than `Hashable`, so types from internally imported modules
/// can be stored without a public retroactive conformance.
struct OrderedSet<Element: OrderedSetElement>: RandomAccessCollection, ExpressibleByArrayLiteral {
    // MARK: - Properties

    private var elements: [Element] = []

    private var lookup: Set<Element.Key> = []

    /// The elements in insertion order.
    var contents: [Element] { elements }

    // MARK: - Lifecycle

    init() {}

    init<S: Sequence>(_ sequence: S) where S.Element == Element {
        sequence.forEach { append($0) }
    }

    init(arrayLiteral elements: Element...) {
        self.init(elements)
    }

    // MARK: - RandomAccessCollection

    var startIndex: Int { elements.startIndex }

    var endIndex: Int { elements.endIndex }

    subscript(position: Int) -> Element { elements[position] }

    // MARK: - Helpers

    /// Will append the given element if it is not already present.
    /// - Parameter element: The element to append.
    /// - Returns: `true` if the element was appended, `false` if it was already present.
    @discardableResult
    mutating func append(_ element: Element) -> Bool {
        guard lookup.insert(element.orderedSetKey).inserted else { return false }
        elements.append(element)
        return true
    }

    func contains(_ element: Element) -> Bool {
        lookup.contains(element.orderedSetKey)
    }

    mutating func removeAll(keepingCapacity keepCapacity: Bool = false) {
        elements.removeAll(keepingCapacity: keepCapacity)
        lookup.removeAll(keepingCapacity: keepCapacity)
    }
}
