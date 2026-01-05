import Foundation

// MARK: - API Network Manager
final class APINetwork {

    // MARK: - Singleton
    static let shared = APINetwork()

    // MARK: - API Configuration
    // TODO: Move this token to a secure configuration (e.g., .xcconfig file or Keychain)
    private let accessToken = "162554b219b4056661a431608cb12781"
    private let baseURL = "https://superheroapi.com/api"

    // MARK: - URL Session
    private let session: URLSession

    // MARK: - Initialization
    private init() {
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.tlsMinimumSupportedProtocolVersion = .TLSv12
        self.session = URLSession(configuration: config)
    }

    // MARK: - Public Methods

    /// Fetches heroes from SuperHero API with pagination support
    /// - Parameters:
    ///   - offset: Starting position for pagination (default: 0)
    ///   - limit: Number of heroes to fetch (default: 20)
    ///   - completion: Completion handler with Result containing heroes or error
    func getHeroes(offset: Int = 0, limit: Int = 20, completion: @escaping (Result<[Hero], Error>) -> Void) {
        // SuperHero API doesn't have a list endpoint, so we'll fetch heroes by ID
        // There are approximately 731 heroes in the database
        let startId = offset + 1
        let endId = min(startId + limit - 1, 731)

        var heroes: [Hero] = []
        let dispatchGroup = DispatchGroup()
        var fetchError: Error?

        for heroId in startId...endId {
            dispatchGroup.enter()
            getHero(by: heroId) { result in
                switch result {
                case .success(let hero):
                    heroes.append(hero)
                case .failure(let error):
                    if fetchError == nil {
                        fetchError = error
                    }
                }
                dispatchGroup.leave()
            }
        }

        dispatchGroup.notify(queue: .main) {
            if let error = fetchError, heroes.isEmpty {
                completion(.failure(error))
            } else {
                // Sort heroes by ID to maintain consistent order
                completion(.success(heroes.sorted { $0.id < $1.id }))
            }
        }
    }

    /// Fetches a single hero by ID
    /// - Parameters:
    ///   - id: Hero ID
    ///   - completion: Completion handler with Result containing hero or error
    func getHero(by id: Int, completion: @escaping (Result<Hero, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/\(accessToken)/\(id)") else {
            completion(.failure(APIError.invalidURL))
            return
        }

        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 30)
        request.httpMethod = "GET"

        session.dataTask(with: request) { [weak self] data, response, error in
            self?.handleSingleHeroResponse(data: data, response: response, error: error, completion: completion)
        }.resume()
    }

    /// Searches heroes by name
    /// - Parameters:
    ///   - name: Hero name to search
    ///   - completion: Completion handler with Result containing heroes or error
    func searchHeroes(by name: String, completion: @escaping (Result<[Hero], Error>) -> Void) {
        let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
        guard let url = URL(string: "\(baseURL)/\(accessToken)/search/\(encodedName)") else {
            completion(.failure(APIError.invalidURL))
            return
        }

        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 30)
        request.httpMethod = "GET"

        session.dataTask(with: request) { [weak self] data, response, error in
            self?.handleSearchResponse(data: data, response: response, error: error, completion: completion)
        }.resume()
    }

    // MARK: - Private Methods

    private func handleSingleHeroResponse(data: Data?, response: URLResponse?, error: Error?, completion: @escaping (Result<Hero, Error>) -> Void) {
        if let error = error {
            completion(.failure(error))
            return
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            completion(.failure(APIError.invalidResponse))
            return
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            completion(.failure(APIError.serverError(statusCode: httpResponse.statusCode)))
            return
        }

        guard let data = data else {
            completion(.failure(APIError.noData))
            return
        }

        do {
            let hero = try JSONDecoder().decode(Hero.self, from: data)
            completion(.success(hero))
        } catch {
            completion(.failure(APIError.decodingError(error)))
        }
    }

    private func handleSearchResponse(data: Data?, response: URLResponse?, error: Error?, completion: @escaping (Result<[Hero], Error>) -> Void) {
        if let error = error {
            completion(.failure(error))
            return
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            completion(.failure(APIError.invalidResponse))
            return
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            completion(.failure(APIError.serverError(statusCode: httpResponse.statusCode)))
            return
        }

        guard let data = data else {
            completion(.failure(APIError.noData))
            return
        }

        do {
            let searchResponse = try JSONDecoder().decode(SearchResponse.self, from: data)
            if searchResponse.response == "success" {
                completion(.success(searchResponse.results ?? []))
            } else {
                completion(.failure(APIError.noData))
            }
        } catch {
            completion(.failure(APIError.decodingError(error)))
        }
    }
}

// MARK: - API Error
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case noData
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL configuration"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let statusCode):
            return "Server error with status code: \(statusCode)"
        case .noData:
            return "No data received from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

// MARK: - Data Models

struct SearchResponse: Codable {
    let response: String
    let resultsFor: String?
    let results: [Hero]?

    enum CodingKeys: String, CodingKey {
        case response
        case resultsFor = "results-for"
        case results
    }
}

struct Hero: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let powerstats: PowerStats?
    let biography: Biography?
    let appearance: Appearance?
    let work: Work?
    let connections: Connections?
    let image: HeroImage?

    var intId: Int {
        Int(id) ?? 0
    }

    var displayDescription: String {
        guard let biography = biography else {
            return "No biography available"
        }

        var description = ""
        if let fullName = biography.fullName, fullName != "-", fullName != name {
            description += "Full Name: \(fullName)\n"
        }

        if let placeOfBirth = biography.placeOfBirth, placeOfBirth != "-" {
            description += "Place of Birth: \(placeOfBirth)\n"
        }

        if let publisher = biography.publisher, publisher != "-" {
            description += "Publisher: \(publisher)\n"
        }

        if let occupation = work?.occupation, occupation != "-" {
            description += "Occupation: \(occupation)\n"
        }

        return description.isEmpty ? "No information available" : description
    }

    var imageURL: URL? {
        guard let urlString = image?.url else { return nil }
        return URL(string: urlString)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Hero, rhs: Hero) -> Bool {
        lhs.id == rhs.id
    }
}

struct PowerStats: Codable, Hashable {
    let intelligence: String?
    let strength: String?
    let speed: String?
    let durability: String?
    let power: String?
    let combat: String?
}

struct Biography: Codable, Hashable {
    let fullName: String?
    let alterEgos: String?
    let aliases: [String]?
    let placeOfBirth: String?
    let firstAppearance: String?
    let publisher: String?
    let alignment: String?

    enum CodingKeys: String, CodingKey {
        case fullName = "full-name"
        case alterEgos = "alter-egos"
        case aliases
        case placeOfBirth = "place-of-birth"
        case firstAppearance = "first-appearance"
        case publisher
        case alignment
    }
}

struct Appearance: Codable, Hashable {
    let gender: String?
    let race: String?
    let height: [String]?
    let weight: [String]?
    let eyeColor: String?
    let hairColor: String?

    enum CodingKeys: String, CodingKey {
        case gender
        case race
        case height
        case weight
        case eyeColor = "eye-color"
        case hairColor = "hair-color"
    }
}

struct Work: Codable, Hashable {
    let occupation: String?
    let base: String?
}

struct Connections: Codable, Hashable {
    let groupAffiliation: String?
    let relatives: String?

    enum CodingKeys: String, CodingKey {
        case groupAffiliation = "group-affiliation"
        case relatives
    }
}

struct HeroImage: Codable, Hashable {
    let url: String?
}