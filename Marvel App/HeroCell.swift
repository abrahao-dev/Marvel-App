import SwiftUI

struct HeroCell: View {
    let hero: Hero
    @State private var isHovered = false

    var body: some View {
        NavigationLink(value: hero) {
            HStack(alignment: .center, spacing: 16) {
                // Image container
                AsyncImage(url: hero.imageURL) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 120, height: 120)
                            .background(Color.gray.opacity(0.1))
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .shadow(radius: isHovered ? 8 : 4)
                    case .failure:
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                            .frame(width: 120, height: 120)
                            .background(Color.gray.opacity(0.1))
                    @unknown default:
                        EmptyView()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(hero.biography?.alignment == "good" ? Color.green.opacity(0.3) :
                               hero.biography?.alignment == "bad" ? Color.red.opacity(0.3) : Color.gray.opacity(0.3), lineWidth: 2)
                )

                // Content container
                VStack(alignment: .leading, spacing: 8) {
                    Text(hero.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .lineLimit(2)

                    // Show publisher and alignment
                    HStack(spacing: 8) {
                        if let publisher = hero.biography?.publisher, publisher != "-" {
                            Text(publisher)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        if let alignment = hero.biography?.alignment {
                            Text("•")
                                .foregroundColor(.secondary)
                            Text(alignment.capitalized)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(alignment == "good" ? .green : alignment == "bad" ? .red : .gray)
                        }
                    }

                    // Show some info from description
                    Text(hero.displayDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Arrow indicator
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .opacity(0.5)
                    .padding(.trailing, 8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(UIColor.systemBackground))
                    .shadow(color: .black.opacity(0.1), radius: isHovered ? 8 : 4)
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
    }
}

#Preview {
    NavigationStack {
        VStack {
            HeroCell(
                hero: Hero(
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
                        aliases: ["Insider", "Matches Malone"],
                        placeOfBirth: "Crest Hill, Bristol Township",
                        firstAppearance: "Detective Comics #27",
                        publisher: "DC Comics",
                        alignment: "good"
                    ),
                    appearance: nil,
                    work: Work(occupation: "Businessman", base: "Batcave"),
                    connections: nil,
                    image: HeroImage(url: "https://www.superherodb.com/pictures2/portraits/10/100/639.jpg")
                )
            )

            HeroCell(hero: Hero(
                id: "346",
                name: "Joker",
                powerstats: nil,
                biography: Biography(
                    fullName: nil,
                    alterEgos: nil,
                    aliases: nil,
                    placeOfBirth: nil,
                    firstAppearance: nil,
                    publisher: "DC Comics",
                    alignment: "bad"
                ),
                appearance: nil,
                work: nil,
                connections: nil,
                image: HeroImage(url: "https://www.superherodb.com/pictures2/portraits/10/100/719.jpg")
            ))
        }
    }
}