//
//  YahooChartResponse.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import Foundation

// Top-level Yahoo chart response
private struct YahooChartResponse: Codable {
    let chart: Chart

    struct Chart: Codable {
        let result: [Result]?
        let error: YahooError?

        struct Result: Codable {
            let timestamp: [Int]?
            let indicators: Indicators?
        }

        struct Indicators: Codable {
            let quote: [Quote]?
        }

        struct Quote: Codable {
            let close: [Double?]?
        }

        struct YahooError: Codable {
            let code: String?
            let description: String?
        }
    }

    struct YahooError: Codable {
        let code: String?
        let description: String?
    }
}

struct YahooHistoryService {

    /// range: "3mo", "6mo", "1y" etc.
    func fetchDailyHistory(symbol: String,
                           range: String) async throws -> [PricePoint] {

        var components = URLComponents(
            string: "https://query1.finance.yahoo.com/v8/finance/chart/\(symbol)"
        )!

        components.queryItems = [
            URLQueryItem(name: "range", value: range),         // "3mo" / "6mo" / "1y"
            URLQueryItem(name: "interval", value: "1d")        // daily candles
        ]

        guard let url = components.url else {
            throw StockServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            throw StockServiceError.badStatusCode(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(YahooChartResponse.self, from: data)

        guard
            let result = decoded.chart.result?.first,
            let timestamps = result.timestamp,
            let quote = result.indicators?.quote?.first,
            let closes = quote.close,
            !timestamps.isEmpty,
            timestamps.count == closes.count
        else {
            throw StockServiceError.historyUnavailable
        }

        var points: [PricePoint] = []

        for (ts, closeOpt) in zip(timestamps, closes) {
            guard let close = closeOpt else { continue } // skip missing values
            let date = Date(timeIntervalSince1970: TimeInterval(ts))
            points.append(PricePoint(date: date, close: close))
        }

        return points.sorted { $0.date < $1.date }
    }
}
