//
//  IndexQuote.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import Foundation

struct IndexQuote: Codable {
    let symbol: String
    let name: String?
    let price: Double
    let change: Double?
    let changesPercentage: Double?

    var priceText: String {
        String(format: "%.2f", price)
    }

    var percentText: String {
        let pct = changesPercentage ?? 0
        return String(format: "%+.2f%%", pct)
    }

    var isUp: Bool {
        (change ?? 0) >= 0
    }
}
