
import SwiftUI

struct StockRowView: View {
    let quote: StockShortQuote

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .shadow(radius: 4)

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(quote.symbol)
                        .font(.headline)
                        .bold()

                    Text("Last price")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(quote.priceFormatted)
                        .font(.title3)
                        .bold()
                        .foregroundStyle(quote.isUp ? .green : .red)
                    Text(quote.changeText)
                        .font(.caption2)
                        .foregroundStyle(quote.isUp ? .green : .red)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .padding(.vertical, 4)
    }
}

struct StockRowView_Previews: PreviewProvider {
    static var previews: some View {
        StockRowView(quote: StockShortQuote(symbol: "AAPL",
                                            price: 189.12,
                                            open: 183.89,
                                            high: 190.00,
                                            low: 182.50,
                                            previousClose: 188.00))
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
