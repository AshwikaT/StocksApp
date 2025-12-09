import Foundation

struct StockShortQuote: Identifiable {
    let symbol: String
    let price: Double

    // Extra fields for detail screen
    let open: Double?
    let high: Double?
    let low: Double?
    let previousClose: Double?

    var id: String { symbol }

    var priceFormatted: String {
        String(format: "$%.2f", price)
    }

    var change: Double {
        guard let previousClose else { return 0 }
        return price - previousClose
    }

    var percentChange: Double {
        guard let previousClose, previousClose != 0 else { return 0 }
        return (price - previousClose) / previousClose * 100
    }

    var changeText: String {
        String(format: "%+.2f (%.2f%%)", change, percentChange)
    }

    var isUp: Bool {
        change >= 0
    }
}

