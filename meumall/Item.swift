//
//  Item.swift
//  meumall
//
//  Created by tangyouchao on 15/5/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
