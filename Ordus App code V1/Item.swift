//
//  Item.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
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
