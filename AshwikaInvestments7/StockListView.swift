
import SwiftUI
import Combine

struct StockListView: View {
    @StateObject var viewModel = StockListViewModel()

    @State private var timer = Timer.publish(every: 30,
                                            on: .main,
                                            in: .common).autoconnect()

  /*  private var mockIndices: [IndexSummary] {
        [
            IndexSummary(name: "Dow Jones", value: "38,123", isUp: true),
            IndexSummary(name: "S&P 500", value: "5,123",  isUp: false),
            IndexSummary(name: "Nasdaq",  value: "17,234", isUp: true)
        ]
    } */

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 12) {

                    IndexSummaryView(indices: viewModel.indexSummaries)

                    if !viewModel.indexCards.isEmpty {
                        IndexCardsRow(cards: viewModel.indexCards)
                    }
                    
                    if viewModel.isLoading && viewModel.visibleStocks.isEmpty {
                        ProgressView("Loading stocks…")
                            .padding()
                    } else {
                        List {
                            Section(header: Text("Market Movers")) {
                                ForEach(viewModel.visibleStocks) { quote in
                                    NavigationLink {
                                        StockDetailView(stock: quote)
                                    } label: {
                                        StockRowView(quote: quote)
                                    }
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollIndicators(.visible)
                        //.frame(maxHeight: 400)
                        .refreshable {
                            await viewModel.refresh()
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Stocks Demo")
            .searchable(text: $viewModel.searchText,
                        placement: .navigationBarDrawer,
                        prompt: "Search symbol (ex: AAPL)")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.runSearch()
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await viewModel.refresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .task {
                await viewModel.loadInitial()
                await viewModel.loadIndexCards()
                await viewModel.loadHeaderIndices()
            }
            .onReceive(timer) { _ in
                Task {
                    await viewModel.refresh()
                    await viewModel.loadIndexCards() 
                    await viewModel.loadHeaderIndices()
                }
            }
        }
    }
}

struct StockListView_Previews: PreviewProvider {
    static var previews: some View {
        StockListView()
    }
}
