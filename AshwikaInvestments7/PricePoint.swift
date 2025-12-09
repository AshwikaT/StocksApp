//
//  PricePoint.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import Foundation

struct PricePoint: Identifiable {
    let date: Date
    let close: Double

    var id: Date { date }
}
