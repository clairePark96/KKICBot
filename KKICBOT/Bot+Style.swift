//
//  Bot+Style.swift
//  KKICBOT
//
//  Created by ParkChaeHyun on 5/28/26.
//

import SwiftUI

extension Bot {
    var tint: Color {
        switch tintName {
        case "orange":
            return .orange
        case "pink":
            return .pink
        case "green":
            return .green
        default:
            return .blue
        }
    }
}
