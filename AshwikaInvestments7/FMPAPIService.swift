
import Foundation

enum StockServiceError: Error, LocalizedError {
    case missingAPIKey
    case invalidURL
    case badStatusCode(Int)
    case decodingFailed
    case historyUnavailable

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Missing FMP API key."
        case .invalidURL:
            return "Could not build request URL."
        case .badStatusCode(let code):
            return "Server returned status code \(code)."
        case .decodingFailed:
            return "Could not read data from server."
        case .historyUnavailable:
            return "Price history unavailable for this symbol."
        }
    }
}

protocol StockService {
    func fetchQuotes(for symbols: [String]) async throws -> [StockShortQuote]
}

// Finnhub quote response: c=current, d=change, dp=%change etc.
private struct FinnhubQuote: Codable {
    let c: Double         // current price
    let d: Double?        // absolute change
    let dp: Double?       // percent change
    let h: Double?        // high
    let l: Double?        // low
    let o: Double?        // open
    let pc: Double?       // previous close
}

private struct FinnhubCandles: Codable {
    let c: [Double]      // close prices
    let t: [Int]         // Unix timestamps
    let s: String        // "ok" or "no_data"
}


struct FMPAPIService: StockService {
    
    private let session: URLSession
    private let apiKey: String
    
    init(session: URLSession = .shared,
         apiKey: String = APIKeys.fmp) {
        self.session = session
        self.apiKey = apiKey
    }
    
/*    func fetchQuotes(for symbols: [String]) async throws -> [StockShortQuote] {
        
        guard !symbols.isEmpty else { return [] }
        guard !apiKey.isEmpty else { throw StockServiceError.missingAPIKey }
        
        var results: [StockShortQuote] = []
        
        for symbol in symbols {
            
            var components = URLComponents(
                string: "https://financialmodelingprep.com/stable/quote-short"
            )!
            
            components.queryItems = [
                URLQueryItem(name: "symbol", value: symbol),
                URLQueryItem(name: "apikey", value: apiKey)
            ]
            
            guard let url = components.url else {
                continue
            }
            
            let (data, response) = try await session.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200..<300).contains(http.statusCode) {
                continue   // skip failed symbol but keep others
            }
            
            let decoded = try JSONDecoder().decode([StockShortQuote].self, from: data)
            
            if let first = decoded.first {
                results.append(first)
            }
        }
        
        return results
    }
 */
    
    func fetchQuotes(for symbols: [String]) async throws -> [StockShortQuote] {

        guard !symbols.isEmpty else { return [] }
        guard !apiKey.isEmpty else { throw StockServiceError.missingAPIKey }

        var results: [StockShortQuote] = []

        for symbol in symbols {

            // Finnhub quote endpoint:
            // https://finnhub.io/api/v1/quote?symbol=XYZ&token=YOUR_TOKEN
            
            var components = URLComponents(
                string: "https://finnhub.io/api/v1/quote"
            )!

            components.queryItems = [
                URLQueryItem(name: "symbol", value: symbol),
                URLQueryItem(name: "token",  value: apiKey)
            ]

            guard let url = components.url else {
                continue
            }

            let (data, response) = try await session.data(from: url)

            if let http = response as? HTTPURLResponse,
               !(200..<300).contains(http.statusCode) {
                // Skip this symbol but keep others
                print("Finnhub error \(http.statusCode) for symbol \(symbol)")
                continue
            }

            do {
                let quote = try JSONDecoder().decode(FinnhubQuote.self, from: data)

                // Map Finnhub -> your app's model
                let stock = StockShortQuote(
                    symbol: symbol,
                    price: quote.c,
                    open: quote.o,
                    high: quote.h,
                    low: quote.l,
                    previousClose: quote.pc
                )

                results.append(stock)
            } catch {
                print("Decoding error for symbol \(symbol):", error)
                continue
            }
        }

        return results
    }

    func fetchDailyHistory(symbol: String,
                               monthsBack: Int) async throws -> [PricePoint] {

            guard !apiKey.isEmpty else { throw StockServiceError.missingAPIKey }

            let calendar = Calendar.current
            let now = Date()
            guard let fromDate = calendar.date(byAdding: .month,
                                               value: -monthsBack,
                                               to: now) else {
                throw StockServiceError.historyUnavailable
            }

            let from = Int(fromDate.timeIntervalSince1970)
            let to = Int(now.timeIntervalSince1970)

            var components = URLComponents(
                string: "https://finnhub.io/api/v1/stock/candle"
            )!

            components.queryItems = [
                URLQueryItem(name: "symbol", value: symbol),
                URLQueryItem(name: "resolution", value: "D"),  // daily candles
                URLQueryItem(name: "from", value: String(from)),
                URLQueryItem(name: "to", value: String(to)),
                URLQueryItem(name: "token", value: apiKey)
            ]

            guard let url = components.url else {
                throw StockServiceError.invalidURL
            }

            let (data, response) = try await session.data(from: url)

            if let http = response as? HTTPURLResponse,
               !(200..<300).contains(http.statusCode) {
                throw StockServiceError.badStatusCode(http.statusCode)
            }

            let candles = try JSONDecoder().decode(FinnhubCandles.self, from: data)

            guard candles.s == "ok",
                  candles.c.count == candles.t.count,
                  !candles.c.isEmpty else {
                throw StockServiceError.historyUnavailable
            }

            // Map timestamps + closes → PricePoint array
            var points: [PricePoint] = []
            for (timestamp, close) in zip(candles.t, candles.c) {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
                points.append(PricePoint(date: date, close: close))
            }

            // Ensure sorted by date
            return points.sorted { $0.date < $1.date }
        }
    
    func fetchIndexQuote(symbol: String) async throws -> IndexQuote? {
        guard !apiKey.isEmpty else { throw StockServiceError.missingAPIKey }
        
        var components = URLComponents(
            string: "https://finnhub.io/api/v1/quote"
        )!
        
        components.queryItems = [
            URLQueryItem(name: "symbol", value: symbol),
            URLQueryItem(name: "apikey", value: apiKey)
        ]
        
        guard let url = components.url else {
            throw StockServiceError.invalidURL
        }
        
        let (data, response) = try await session.data(from: url)
        
        if let http = response as? HTTPURLResponse,
           !(200..<300).contains(http.statusCode) {
            throw StockServiceError.badStatusCode(http.statusCode)
        }
        
        let quotes = try JSONDecoder().decode([IndexQuote].self, from: data)
        return quotes.first
    }
    
    /// DIA ≈ Dow, SPY ≈ S&P 500, QQQ ≈ Nasdaq
    func fetchHeaderIndexQuotes() async throws -> [IndexQuote] {
        let symbols = ["DIA", "SPY", "QQQ"]
        var results: [IndexQuote] = []
        
        for symbol in symbols {
            if let quote = try await fetchIndexQuote(symbol: symbol) {
                results.append(quote)
            }
        }
        return results
    }
    
    
}
