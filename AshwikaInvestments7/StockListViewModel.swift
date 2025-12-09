
import Foundation
import SwiftUI
import Combine

@MainActor
final class StockListViewModel: ObservableObject {

    @Published var allStocks: [StockShortQuote] = []
    @Published var visibleStocks: [StockShortQuote] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var searchText: String = "" {
        didSet { filterStocks() }
    }
    @Published var indexSummaries: [IndexSummary] = []
    @Published var indexCards: [IndexCard] = []


    //private let defaultSymbols = ["AAPL", "MSFT", "GOOG", "AMZN", "TSLA", "META"]
    
    private let defaultSymbols = ["AAPL", "MSFT", "GOOG", "AMZN", "TSLA", "META", "HPE"]

    //private let defaultSymbols = ["AAPL"]

    private let service: StockService

    init(service: StockService = FMPAPIService()) {
        self.service = service
    }

    func loadInitial() async {
        await loadQuotes(symbols: defaultSymbols)
    }

    func refresh() async {
        await loadQuotes(symbols: defaultSymbols)
    }

    private func loadQuotes(symbols: [String]) async {
        isLoading = true
        errorMessage = nil

        do {
            let quotes = try await service.fetchQuotes(for: symbols)
            allStocks = quotes
            filterStocks()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func filterStocks() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            visibleStocks = allStocks
            return
        }

        visibleStocks = allStocks.filter { quote in
            quote.symbol.lowercased().contains(trimmed.lowercased())
        }
    }
    
    func loadHeaderIndices() async {
        guard let fmpService = service as? FMPAPIService else { return }

        do {
            let quotes = try await fmpService.fetchHeaderIndexQuotes()
            indexSummaries = quotes.map { quote in
                IndexSummary(
                    name: nameForSymbol(quote.symbol),
                    value: quote.priceText,
                    changeText: quote.percentText,
                    isUp: quote.isUp
                )
            }
        } catch {
            print("Header index error:", error)
        }
    }
    
    func runSearch() async {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            // empty search → show all
            visibleStocks = allStocks
            return
        }

        let target = trimmed.uppercased()

        // 1) If we already have it, just show that one
        if let existing = allStocks.first(where: {
            $0.symbol.uppercased() == target
        }) {
            visibleStocks = [existing]
            return
        }

        // 2) Otherwise, fetch from API
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let fetched = try await service.fetchQuotes(for: [target])

            if let stock = fetched.first {
                // Add it to the master list so we remember it
                allStocks.append(stock)
                visibleStocks = [stock]
            } else {
                visibleStocks = []
                errorMessage = "No quote found for \(target)"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadIndexCards() async {
        // Use ETFs as proxies for indices
        let symbols = ["DIA", "SPY", "QQQ"]

        do {
            let quotes = try await service.fetchQuotes(for: symbols)

            indexCards = quotes.map { quote in
                let title: String
                switch quote.symbol.uppercased() {
                case "DIA": title = "Dow Jones"
                case "SPY": title = "S&P 500"
                case "QQQ": title = "Nasdaq"
                default:    title = quote.symbol
                }

                return IndexCard(
                    title: title,
                    symbol: quote.symbol,
                    priceText: quote.priceFormatted,
                    changeText: quote.changeText,
                    isUp: quote.isUp
                )
            }
        } catch {
            print("Index card error:", error)
        }
    }

    
    private func nameForSymbol(_ symbol: String) -> String {
        switch symbol {
        case "DIA": return "Dow Jones"
        case "SPY": return "S&P 500"
        case "QQQ": return "Nasdaq"
        default:    return symbol
        }
    }

}
