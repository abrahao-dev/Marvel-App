import SwiftUI

struct HeroDetailView: View {
    let hero: Hero

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero Image with gradient overlay
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: hero.imageURL) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(height: 350)
                                .frame(maxWidth: .infinity)
                                .background(Color.gray.opacity(0.1))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 350)
                                .frame(maxWidth: .infinity)
                                .clipped()
                        case .failure:
                            Image(systemName: "person.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                                .frame(height: 350)
                                .frame(maxWidth: .infinity)
                                .background(Color.gray.opacity(0.1))
                        @unknown default:
                            EmptyView()
                        }
                    }

                    // Gradient overlay for better text readability
                    LinearGradient(
                        gradient: Gradient(colors: [.clear, .black.opacity(0.7)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                }

                // Hero Info
                VStack(alignment: .leading, spacing: 20) {
                    // Name and alignment badge
                    HStack {
                        Text(hero.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Spacer()

                        if let alignment = hero.biography?.alignment {
                            Text(alignment.capitalized)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(alignment == "good" ? Color.green : alignment == "bad" ? Color.red : Color.gray)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }

                    Divider()

                    // Power Stats
                    if let powerstats = hero.powerstats {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Power Stats")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            PowerStatRow(name: "Intelligence", value: powerstats.intelligence)
                            PowerStatRow(name: "Strength", value: powerstats.strength)
                            PowerStatRow(name: "Speed", value: powerstats.speed)
                            PowerStatRow(name: "Durability", value: powerstats.durability)
                            PowerStatRow(name: "Power", value: powerstats.power)
                            PowerStatRow(name: "Combat", value: powerstats.combat)
                        }

                        Divider()
                    }

                    // Biography
                    if let biography = hero.biography {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Biography")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            if let fullName = biography.fullName, fullName != "-" {
                                InfoRow(label: "Full Name", value: fullName)
                            }

                            if let placeOfBirth = biography.placeOfBirth, placeOfBirth != "-" {
                                InfoRow(label: "Place of Birth", value: placeOfBirth)
                            }

                            if let publisher = biography.publisher, publisher != "-" {
                                InfoRow(label: "Publisher", value: publisher)
                            }

                            if let firstAppearance = biography.firstAppearance, firstAppearance != "-" {
                                InfoRow(label: "First Appearance", value: firstAppearance)
                            }
                        }

                        Divider()
                    }

                    // Appearance
                    if let appearance = hero.appearance {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Appearance")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            if let gender = appearance.gender, gender != "-" {
                                InfoRow(label: "Gender", value: gender)
                            }

                            if let race = appearance.race, race != "-" {
                                InfoRow(label: "Race", value: race)
                            }

                            if let height = appearance.height?.joined(separator: " / "), height != "-" {
                                InfoRow(label: "Height", value: height)
                            }

                            if let weight = appearance.weight?.joined(separator: " / "), weight != "-" {
                                InfoRow(label: "Weight", value: weight)
                            }
                        }

                        Divider()
                    }

                    // Work
                    if let work = hero.work {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Work")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            if let occupation = work.occupation, occupation != "-" {
                                InfoRow(label: "Occupation", value: occupation)
                            }

                            if let base = work.base, base != "-" {
                                InfoRow(label: "Base", value: base)
                            }
                        }

                        Divider()
                    }

                    // Connections
                    if let connections = hero.connections {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Connections")
                                .font(.headline)
                                .foregroundColor(.secondary)

                            if let groupAffiliation = connections.groupAffiliation, groupAffiliation != "-" {
                                InfoRow(label: "Group Affiliation", value: groupAffiliation)
                            }

                            if let relatives = connections.relatives, relatives != "-" {
                                InfoRow(label: "Relatives", value: relatives)
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 50)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Helper views
struct PowerStatRow: View {
    let name: String
    let value: String?

    var body: some View {
        if let value = value, value != "null", let intValue = Int(value) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(name)
                        .font(.subheadline)
                    Spacer()
                    Text("\(intValue)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.blue)
                            .frame(width: geometry.size.width * CGFloat(intValue) / 100)
                    }
                }
                .frame(height: 8)
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.body)
        }
    }
}

#Preview {
    NavigationStack {
        HeroDetailView(hero: Hero(
            id: "70",
            name: "Batman",
            powerstats: PowerStats(
                intelligence: "100",
                strength: "26",
                speed: "27",
                durability: "50",
                power: "47",
                combat: "100"
            ),
            biography: Biography(
                fullName: "Bruce Wayne",
                alterEgos: "No alter egos found.",
                aliases: ["Insider", "Matches Malone", "The Dark Knight"],
                placeOfBirth: "Crest Hill, Bristol Township; Gotham County",
                firstAppearance: "Detective Comics #27",
                publisher: "DC Comics",
                alignment: "good"
            ),
            appearance: Appearance(
                gender: "Male",
                race: "Human",
                height: ["6'2", "188 cm"],
                weight: ["210 lb", "95 kg"],
                eyeColor: "blue",
                hairColor: "black"
            ),
            work: Work(
                occupation: "Businessman",
                base: "Batcave, Stately Wayne Manor, Gotham City"
            ),
            connections: Connections(
                groupAffiliation: "Batman Family, Batman Incorporated, Justice League",
                relatives: "Damian Wayne (son), Dick Grayson (adopted son)"
            ),
            image: HeroImage(url: "https://www.superherodb.com/pictures2/portraits/10/100/639.jpg")
        ))
    }
}