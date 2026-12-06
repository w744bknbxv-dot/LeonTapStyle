import SwiftUI

struct Skin: Identifiable {
    let id = UUID()
    let name: String
    let weapon: String
    let rarity: String
    let color: Color
}

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var selectedCategory = "Все"
    @State private var search = ""
    @State private var favorites: Set<String> = []

    private let categories = ["Все", "Винтовки", "Пистолеты", "Ножи", "Перчатки"]
    private let skins = [
        Skin(name: "Dragon Glass", weapon: "AKR", rarity: "Arcane", color: .purple),
        Skin(name: "Neon Rider", weapon: "M4", rarity: "Legendary", color: .pink),
        Skin(name: "Frostbite", weapon: "AWM", rarity: "Epic", color: .cyan),
        Skin(name: "Golden Scale", weapon: "USP", rarity: "Legendary", color: .orange),
        Skin(name: "Violet Flame", weapon: "Karambit", rarity: "Arcane", color: .purple),
        Skin(name: "Phantom", weapon: "Gloves", rarity: "Epic", color: .blue)
    ]

    private var filteredSkins: [Skin] {
        skins.filter { skin in
            let matchesSearch = search.isEmpty ||
                skin.name.localizedCaseInsensitiveContains(search) ||
                skin.weapon.localizedCaseInsensitiveContains(search)
            let matchesCategory = selectedCategory == "Все" ||
                (selectedCategory == "Винтовки" && ["AKR", "M4", "AWM"].contains(skin.weapon)) ||
                (selectedCategory == "Пистолеты" && ["USP"].contains(skin.weapon)) ||
                (selectedCategory == "Ножи" && skin.weapon == "Karambit") ||
                (selectedCategory == "Перчатки" && skin.weapon == "Gloves")
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                if selectedTab == 0 {
                    catalog
                } else if selectedTab == 1 {
                    favoritesView
                } else {
                    profileView
                }
                bottomBar
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("LEONTAP").font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("SKIN COLLECTION").font(.system(size: 9, weight: .bold))
                    .tracking(3).foregroundStyle(.cyan)
            }
            Spacer()
            Image(systemName: "bolt.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.cyan)
                .padding(12)
                .background(Color.cyan.opacity(0.12), in: Circle())
        }
        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 18)
    }

    private var catalog: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Коллекция скинов").font(.system(size: 23, weight: .bold))
                        Text("Визуальный каталог и предпросмотр")
                            .font(.system(size: 12)).foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                    Text("DEMO").font(.system(size: 10, weight: .black))
                        .foregroundStyle(.cyan).padding(.horizontal, 10).padding(.vertical, 6)
                        .background(.cyan.opacity(0.12), in: Capsule())
                }

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.45))
                    TextField("Найти скин или оружие", text: $search)
                        .font(.system(size: 14)).tint(.cyan)
                }
                .padding(14).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { category in
                            Button {
                                selectedCategory = category
                            } label: {
                                Text(category).font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(selectedCategory == category ? .black : .white.opacity(0.7))
                                    .padding(.horizontal, 15).padding(.vertical, 10)
                                    .background(selectedCategory == category ? Color.cyan : Color.white.opacity(0.07),
                                                in: Capsule())
                            }
                        }
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 13) {
                    ForEach(filteredSkins) { skin in
                        skinCard(skin)
                    }
                }

                Text("Это самостоятельный визуальный каталог. Он не меняет инвентарь и файлы Standoff 2.")
                    .font(.system(size: 11)).foregroundStyle(.white.opacity(0.4))
                    .padding(.top, 4)
            }
            .padding(.horizontal, 18).padding(.bottom, 20)
        }
    }

    private func skinCard(_ skin: Skin) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(LinearGradient(colors: [skin.color.opacity(0.32), Color.white.opacity(0.025)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: iconFor(skin.weapon))
                    .font(.system(size: 42, weight: .light))
                    .foregroundStyle(skin.color)
                    .shadow(color: skin.color.opacity(0.5), radius: 15)
                VStack {
                    HStack {
                        Text(skin.rarity.uppercased())
                            .font(.system(size: 8, weight: .black)).tracking(1)
                            .padding(6).background(.black.opacity(0.35), in: Capsule())
                        Spacer()
                        Button {
                            if favorites.contains(skin.name) { favorites.remove(skin.name) }
                            else { favorites.insert(skin.name) }
                        } label: {
                            Image(systemName: favorites.contains(skin.name) ? "heart.fill" : "heart")
                                .foregroundStyle(favorites.contains(skin.name) ? .pink : .white)
                        }
                    }
                    Spacer()
                }.padding(9)
            }
            .frame(height: 112)

            VStack(alignment: .leading, spacing: 3) {
                Text(skin.name).font(.system(size: 14, weight: .bold)).lineLimit(1)
                Text(skin.weapon).font(.system(size: 11)).foregroundStyle(.white.opacity(0.5))
            }
        }
        .padding(9)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    private var favoritesView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Избранное").font(.system(size: 24, weight: .bold))
                let saved = skins.filter { favorites.contains($0.name) }
                if saved.isEmpty {
                    ContentUnavailableView("Пока пусто", systemImage: "heart",
                                           description: Text("Добавляй скины в избранное из каталога."))
                        .padding(.top, 60)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 13) {
                        ForEach(saved) { skin in skinCard(skin) }
                    }
                }
            }.padding(18)
        }
    }

    private var profileView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 68)).foregroundStyle(.cyan)
            Text("Гость").font(.system(size: 22, weight: .bold))
            Text("LeonTap Style — визуальный каталог")
                .font(.system(size: 13)).foregroundStyle(.white.opacity(0.5))
            Text("Версия 1.0 • Demo")
                .font(.system(size: 11, weight: .medium)).foregroundStyle(.cyan)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bottomBar: some View {
        HStack {
            tabButton("square.grid.2x2.fill", title: "Каталог", index: 0)
            tabButton("heart.fill", title: "Избранное", index: 1)
            tabButton("person.fill", title: "Профиль", index: 2)
        }
        .padding(.top, 12).padding(.bottom, 8)
        .background(Color.black.opacity(0.35))
    }

    private func tabButton(_ icon: String, title: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(selectedTab == index ? .cyan : .white.opacity(0.38))
            .frame(maxWidth: .infinity)
        }
    }

    private func iconFor(_ weapon: String) -> String {
        switch weapon {
        case "Karambit": return "triangle"
        case "Gloves": return "hand.raised.fill"
        case "USP": return "scope"
        case "AWM": return "scope"
        default: return "crosshair"
        }
    }
}
