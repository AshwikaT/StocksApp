//
//  StockDetailView.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import SwiftUI
import Charts

struct StockDetailView: View {
    let stock: StockShortQuote

    // NEW:
        @State private var selectedRange: RangeOption = .threeMonths
        @State private var history: [PricePoint] = []
        @State private var isHistoryLoading = false
        @State private var historyError: String?

    //private let historyService = FMPAPIService()
        private let historyService = YahooHistoryService()
    
    enum RangeOption: String, CaseIterable, Identifiable {
        case threeMonths = "3M"
        case sixMonths   = "6M"
        case oneYear     = "1Y"
        
        var id: String { rawValue }
        
        var monthsBack: Int {
            switch self {
            case .threeMonths: return 3
            case .sixMonths:   return 6
            case .oneYear:     return 12
            }
        }
        
        var yahooRange: String {
                switch self {
                case .threeMonths: return "3mo"
                case .sixMonths:   return "6mo"
                case .oneYear:     return "1y"
                }
            }
    }
            
    var body: some View {
        List {
            Section("Overview") {
                detailRow(label: "Symbol", value: stock.symbol)
                detailRow(label: "Last price", value: stock.priceFormatted)
                detailRow(label: "Change", value: stock.changeText,
                          valueColor: stock.isUp ? .green : .red)
            }

            Section("Day range") {
                detailRow(label: "Open", value: formatted(stock.open))
                detailRow(label: "High", value: formatted(stock.high))
                detailRow(label: "Low",  value: formatted(stock.low))
                detailRow(label: "Prev close", value: formatted(stock.previousClose))
            }
            Section("Price history") {

                // Range picker
                Picker("Range", selection: $selectedRange) {
                    ForEach(RangeOption.allCases) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedRange) { _ in
                    Task { await loadHistory() }
                }

                // Chart / loading / error
                if isHistoryLoading {
                    ProgressView("Loading history…")
                        .frame(maxWidth: .infinity, minHeight: 120)
                } else if let error = historyError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                } else if history.isEmpty {
                    Text("No data available.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Chart(history) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Price", point.close)
                        )
                        .interpolationMethod(.monotone)
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 4))
                    }
                    .frame(height: 220)
                }
            }
        }
        .navigationTitle(stock.symbol)
        .task {
            await loadHistory()
        }
    }

    private func formatted(_ value: Double?) -> String {
        guard let value else { return "--" }
        return String(format: "$%.2f", value)
    }
    
    private func loadHistory() async {
        isHistoryLoading = true
           historyError = nil

           do {
               history = try await historyService.fetchDailyHistory(
                   symbol: stock.symbol,
                   range: selectedRange.yahooRange
               )
           } catch {
               history = []
               historyError = error.localizedDescription
           }

           isHistoryLoading = false
    }


    private func detailRow(label: String,
                           value: String,
                           valueColor: Color? = nil) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(valueColor ?? .primary)
        }
    }
}

struct StockDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sample = StockShortQuote(
            symbol: "AAPL",
            price: 185.12,
            open: 183.89,
            high: 186.11,
            low: 182.50,
            previousClose: 184.00
        )
        NavigationStack {
            StockDetailView(stock: sample)
        }
    }
}
