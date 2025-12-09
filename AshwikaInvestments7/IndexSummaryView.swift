
import SwiftUI

struct IndexSummary: Identifiable {
    let id = UUID()
    let name: String          // "Dow Jones"
    let value: String         // "38,123.45"
    let changeText: String    // "+0.45%"
    let isUp: Bool
}

struct IndexSummaryView: View {
    let indices: [IndexSummary]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(indices) { index in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(index.name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text(index.value)
                            .font(.headline)
                            .bold()

                        Text(index.changeText)
                            .font(.caption2)
                            .foregroundStyle(index.isUp ? .green : .red)
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground))
                            .shadow(radius: 3)
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}


struct IndexSummaryView_Previews: PreviewProvider {
    static var previews: some View {
        IndexSummaryView(indices: [
            IndexSummary(name: "Dow Jones", value: "38,123.45", changeText: "+0.45%", isUp: true),
            IndexSummary(name: "S&P 500", value: "5,123.90", changeText: "+0.45%", isUp: false),
            IndexSummary(name: "Nasdaq",  value: "17,234.10", changeText: "+0.45%", isUp: true)
        ])
    }
}
