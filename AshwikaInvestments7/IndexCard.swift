//
//  IndexCard.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import Foundation
import SwiftUI

struct IndexCard: Identifiable {
    let id = UUID()
    let title: String      // "Dow Jones", "S&P 500", "Nasdaq"
    let symbol: String     // "DIA", "SPY", "QQQ"
    let priceText: String  // "$485.32"
    let changeText: String // "+1.23% (2.10)"
    let isUp: Bool
}
