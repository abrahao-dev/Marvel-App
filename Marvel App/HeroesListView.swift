import SwiftUI

struct HeroesListView: View {
    @State private var heroes: [Hero] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var currentOffset = 0
    @State private var hasMoreContent = true
    @State private var isFirstLoad = true

    private let itemsPerPage = 20
    private let initialLoadCount = 10

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .edgesIgnoringSafeArea(.all)

                if heroes.isEmpty && isLoading {
                    if isFirstLoad {
                        LoadingView(message: "Assembling Heroes...")
                            .transition(.opacity)
                    } else {
                        ProgressView("Loading...")
                    }
                } else if let errorMessage = errorMessage {
                    ErrorView(message: errorMessage) {
                        refreshData()
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // App Description Header
                            VStack(spacing: 16) {
                                Text("SuperHero Database")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.blue, .purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )

                                Text("Explore the complete database of superheroes and villains from all universes. Get detailed information including powers, biography, appearance, and connections.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .padding(.vertical, 24)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(UIColor.systemBackground))
                                    .shadow(color: .black.opacity(0.1), radius: 8)
                            )
                            .padding(.horizontal)
                            .padding(.top)

                            // Characters Section
                            VStack(alignment: .leading, spacing: 12) {
                                Text("All Characters")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal)

                                // Characters List
                                LazyVStack(spacing: 0) {
                                    ForEach(heroes) { hero in
                                        HeroCell(hero: hero)
                                            .onAppear {
                                                if hero.id == heroes.last?.id && hasMoreContent {
                                                    loadMoreContent()
                                                }
                                            }

                                        if hero.id != heroes.last?.id {
                                            Divider()
                                                .padding(.horizontal)
                                        }
                                    }

                                    if isLoading {
                                        ProgressView()
                                            .frame(height: 100)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                        }
                        .padding(.bottom)
                    }
                    .refreshable {
                        await refreshDataAsync()
                    }
                }
            }
            .navigationTitle(heroes.isEmpty && isLoading && isFirstLoad ? "" : "SuperHeroes")
            .navigationBarHidden(heroes.isEmpty && isLoading && isFirstLoad)
            .navigationDestination(for: Hero.self) { hero in
                HeroDetailView(hero: hero)
            }
        }
        .onAppear {
            if heroes.isEmpty {
                loadInitialHeroes()
            }
        }
    }

    private func refreshDataAsync() async {
        currentOffset = 0
        hasMoreContent = true

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            APINetwork.shared.getHeroes(offset: 0, limit: itemsPerPage) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let newHeroes):
                        self.heroes = newHeroes
                        self.currentOffset = newHeroes.count
                        self.hasMoreContent = newHeroes.count == self.itemsPerPage
                        self.errorMessage = nil
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                    continuation.resume()
                }
            }
        }
    }

    private func refreshData() {
        currentOffset = 0
        heroes.removeAll()
        hasMoreContent = true
        loadHeroes()
    }

    private func loadMoreContent() {
        guard !isLoading && hasMoreContent else { return }
        loadHeroes()
    }

    private func loadInitialHeroes() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        // Add delay for initial loading animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            APINetwork.shared.getHeroes(offset: 0, limit: initialLoadCount) { result in
                DispatchQueue.main.async {
                    isLoading = false
                    isFirstLoad = false

                    switch result {
                    case .success(let newHeroes):
                        heroes = newHeroes
                        currentOffset = newHeroes.count
                        hasMoreContent = newHeroes.count == initialLoadCount
                    case .failure(let error):
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    private func loadHeroes() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        APINetwork.shared.getHeroes(offset: currentOffset, limit: itemsPerPage) { result in
            DispatchQueue.main.async {
                isLoading = false

                switch result {
                case .success(let newHeroes):
                    heroes.append(contentsOf: newHeroes)
                    currentOffset += newHeroes.count
                    hasMoreContent = newHeroes.count == itemsPerPage

                case .failure(let error):
                    if heroes.isEmpty {
                        errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
}

#Preview {
    HeroesListView()
}