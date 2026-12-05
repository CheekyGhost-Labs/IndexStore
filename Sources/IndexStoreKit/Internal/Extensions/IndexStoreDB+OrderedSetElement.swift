//
//  IndexStoreDB+OrderedSetElement.swift
//
//
//  Copyright (c) CheekyGhost Labs 2023. All Rights Reserved.
//

internal import IndexStoreDB

// `IndexStoreDB` is imported internally, so its types cannot be given a (public) retroactive `Hashable` conformance.
// Instead they provide a hashable key for use as `OrderedSet` elements.

extension SymbolOccurrence: OrderedSetElement {
    struct Key: Hashable {
        let symbol: Symbol
        let location: SymbolLocation.Key
        let roles: SymbolRole.RawValue
        let relations: [SymbolRelation.Key]
    }

    var orderedSetKey: Key {
        Key(
            symbol: symbol,
            location: location.orderedSetKey,
            roles: roles.rawValue,
            relations: relations.map(\.orderedSetKey)
        )
    }
}

extension SymbolLocation: OrderedSetElement {
    struct Key: Hashable {
        let path: String
        let moduleName: String
        let isSystem: Bool
        let line: Int
        let utf8Column: Int
    }

    var orderedSetKey: Key {
        Key(path: path, moduleName: moduleName, isSystem: isSystem, line: line, utf8Column: utf8Column)
    }
}

extension SymbolRelation: OrderedSetElement {
    struct Key: Hashable {
        let symbol: Symbol
        let roles: SymbolRole.RawValue
    }

    var orderedSetKey: Key {
        Key(symbol: symbol, roles: roles.rawValue)
    }
}

extension SourceSymbol: OrderedSetElement {
    var orderedSetKey: SourceSymbol { self }
}
