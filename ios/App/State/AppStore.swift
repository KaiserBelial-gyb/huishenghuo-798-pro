import Foundation
import SwiftUI

enum MainTab: Int, CaseIterable {
    case home = 0
    case nfc = 1
    case me = 2
}

@MainActor
final class AppStore: ObservableObject {
    @Published var token: String = ""
    @Published var uid: String = ""
    @Published var user: UserInfo?
    @Published var favorites: [DeviceInfo] = []
    @Published var wallets: [WalletInfo] = []
    @Published var isLoadingMaster: Bool = false
    @Published var bannerMessage: String?

    @Published var selectedTab: MainTab = .home
    @Published var showScanner: Bool = false
    @Published var activeDeviceID: String?
    @Published var showLoginSheet: Bool = false

    private let tokenKey = "ilife798_pro_token"
    private let uidKey = "ilife798_pro_uid"
    private let favCacheKey = "ilife798_pro_favs_v1"

    var isLoggedIn: Bool {
        !token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init() {
        let savedToken = UserDefaults.standard.string(forKey: tokenKey) ?? ""
        let savedUid = UserDefaults.standard.string(forKey: uidKey) ?? ""
        self.token = savedToken
        self.uid = savedUid
        ApiClient.shared.token = savedToken

        if let data = UserDefaults.standard.data(forKey: favCacheKey),
           let cached = try? JSONDecoder().decode([DeviceInfo].self, from: data) {
            self.favorites = cached
        }
        syncWidgets()
    }

    func applyLogin(token: String, uid: String?) async {
        let cleanToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanToken.isEmpty else { return }
        self.token = cleanToken
        self.uid = uid ?? ""
        ApiClient.shared.token = cleanToken
        UserDefaults.standard.set(cleanToken, forKey: tokenKey)
        UserDefaults.standard.set(self.uid, forKey: uidKey)
        self.showLoginSheet = false
        await refreshMaster()
    }

    func refreshMaster() async {
        guard isLoggedIn else {
            syncWidgets()
            return
        }
        isLoadingMaster = true
        defer { isLoadingMaster = false }
        do {
            let master = try await ApiClient.shared.fetchMaster()
            self.user = master.account
            let sorted = sortFavorites(master.favos ?? [])
            self.favorites = sorted
            if let encoded = try? JSONEncoder().encode(sorted) {
                UserDefaults.standard.set(encoded, forKey: favCacheKey)
            }
            syncWidgets()
            if let ws = try? await ApiClient.shared.fetchWallets() {
                self.wallets = ws
            }
        } catch ApiError.unauthorized {
            signOutLocal()
            bannerMessage = "登录已过期，请重新登录"
        } catch {
            bannerMessage = error.localizedDescription
        }
    }

    func logout() async {
        await ApiClient.shared.logout()
        signOutLocal()
    }

    private func signOutLocal() {
        token = ""
        uid = ""
        user = nil
        favorites = []
        wallets = []
        ApiClient.shared.token = ""
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: uidKey)
        UserDefaults.standard.removeObject(forKey: favCacheKey)
        SharedWidgetStore.clear()
    }

    func updateDeviceInList(_ updated: DeviceInfo) {
        if let idx = favorites.firstIndex(where: { $0.id == updated.id }) {
            favorites[idx] = updated
            favorites = sortFavorites(favorites)
            if let encoded = try? JSONEncoder().encode(favorites) {
                UserDefaults.standard.set(encoded, forKey: favCacheKey)
            }
            syncWidgets()
        }
    }

    func syncWidgets() {
        guard isLoggedIn else {
            SharedWidgetStore.save(WidgetSnapshot(loggedIn: false, devices: []))
            return
        }
        let topThree = selectTopThree(favorites).map {
            WidgetDeviceSlot(id: $0.id, name: $0.name, status: $0.statusLabel)
        }
        SharedWidgetStore.save(WidgetSnapshot(loggedIn: true, devices: topThree))
    }

    func handleDeepLink(_ url: URL) {
        guard url.scheme?.lowercased() == "huishenghuo798" else { return }
        let host = (url.host ?? "").lowercased()
        switch host {
        case "scan":
            selectedTab = .home
            if isLoggedIn {
                showScanner = true
            } else {
                showLoginSheet = true
            }
        case "nfc":
            selectedTab = .nfc
        case "device":
            selectedTab = .home
            if let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let id = comps.queryItems?.first(where: { $0.name == "id" })?.value,
               !id.isEmpty {
                if isLoggedIn {
                    activeDeviceID = id
                } else {
                    showLoginSheet = true
                }
            }
        default:
            selectedTab = .home
        }
    }

    private func sortFavorites(_ list: [DeviceInfo]) -> [DeviceInfo] {
        list.sorted { a, b in
            let s1 = a.status ?? 0
            let s2 = b.status ?? 0
            if s1 != s2 { return s1 > s2 }
            let g1 = a.gene?.status ?? 0
            let g2 = b.gene?.status ?? 0
            return g1 > g2
        }
    }

    private func selectTopThree(_ list: [DeviceInfo]) -> [DeviceInfo] {
        var primary: [DeviceInfo] = []
        var fallback: [DeviceInfo] = []
        for dev in list {
            if dev.isWaterDevice {
                primary.append(dev)
                if primary.count == 3 { return primary }
            } else if fallback.count < 3 {
                fallback.append(dev)
            }
        }
        for dev in fallback where primary.count < 3 {
            primary.append(dev)
        }
        return primary
    }
}
