//
//  IndexCardsRow.swift
//  AshwikaInvestments7
//
//  Created by Ashwika on 12/7/25.
//


import SwiftUI

struct IndexCardsRow: View {
    let cards: [IndexCard]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(cards) { card in
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.title)
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    Text(card.priceText)
                        .font(.headline)
                        .bold()

                    Text(card.changeText)
                        .font(.caption2)
                        .foregroundStyle(card.isUp ? .green : .red)
                }
                .padding(10)
                .frame(maxWidth: .infinity)      // 👈 THIS makes each card stretch equally
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemBackground))
                        .shadow(radius: 3)
                )
                .contentShape(Rectangle())
            }
        }
        .padding(.horizontal)
    }

}

struct IndexCardsRow_Previews: PreviewProvider {
    static var previews: some View {
        IndexCardsRow(cards: [
            IndexCard(title: "Dow Jones", symbol: "DIA",
                      priceText: "485.32", changeText: "+0.45%", isUp: true),
            IndexCard(title: "S&P 500", symbol: "SPY",
                      priceText: "685.69", changeText: "-0.12%", isUp: false),
            IndexCard(title: "Nasdaq", symbol: "QQQ",
                      priceText: "625.48", changeText: "+1.02%", isUp: true)
        ])
    }
}
