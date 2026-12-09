// Copyright (c) 2018-2020 XMLCoder contributors
//
// This software is released under the MIT License.
// https://opensource.org/licenses/MIT
//
//  Created by Vincent Esche on 11/19/18.
//

struct KeyedBox {
    typealias Key = String
    typealias Attribute = SimpleBox
    typealias Element = Box

    typealias Attributes = KeyedStorage<Key, Attribute>
    typealias Elements = KeyedStorage<Key, Element>

    var elements = Elements()
    var attributes = Attributes()

    var unboxed: (elements: Elements, attributes: Attributes) {
        (
            elements: elements,
            attributes: attributes
        )
    }

    var value: SimpleBox? {
        elements.values.first as? SimpleBox
    }
}

extension KeyedBox {
    init(elements: some Sequence<(Key, Element)>, attributes: some Sequence<(Key, Attribute)>) {
        let elements = Elements(elements)
        let attributes = Attributes(attributes)
        self.init(elements: elements, attributes: attributes)
    }
}

extension KeyedBox: Box {
    var isNull: Bool {
        false
    }

    var xmlString: String? {
        nil
    }
}

extension KeyedBox: CustomStringConvertible {
    var description: String {
        "{attributes: \(attributes), elements: \(elements)}"
    }
}
