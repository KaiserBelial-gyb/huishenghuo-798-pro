import SwiftUI

struct MeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var bills: [BillItem] = []
    @State private var isLoadingBills = false

    private var totalBalance: Double {
        store.wallets.reduce(0) { $0 + ($1.total ?? 0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    profileCard

                    if store.isLoggedIn {
                        walletCard
                        billsCard
                        logoutButton
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 108)
            }
            .navigationBarHidden(true)
            .task(id: store.token) {
                if store.isLoggedIn {
                    await loadBills()
                } else {
                    bills = []
                }
            }
            .refreshable {
                await store.refreshMaster()
                if store.isLoggedIn {
                    await loadBills()
                }
            }
        }
    }

    private var profileCard: some View {
        LiquidGlassCard {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 54, height: 54)
                    Image(systemName: "person.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(store.isLoggedIn ? (store.user?.name ?? "798 用户") : "未登录")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(GlassPalette.primaryText)
                    if let phone = store.user?.pn, !phone.isEmpty {
                        Text(phone)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(GlassPalette.secondaryText)
                    } else {
                        Text("惠生活798 Pro · iOS")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(GlassPalette.secondaryText)
                    }
                }

                Spacer()

                if !store.isLoggedIn {
                    Button("登录") {
                        store.showLoginSheet = true
                    }
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(GlassPalette.accentBlue))
                }
            }
        }
    }

    private var walletCard: some View {
        LiquidGlassCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("账户余额")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GlassPalette.secondaryText)
                    Text(String(format: "¥ %.2f", totalBalance))
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(GlassPalette.primaryText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("常用设备")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GlassPalette.secondaryText)
                    Text("\(store.favorites.count)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(GlassPalette.accentBlue)
                }
            }
        }
    }

    private var billsCard: some View {
        LiquidGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("最近账单")
                        .font(.system(size: 15.5, weight: .bold))
                        .foregroundStyle(GlassPalette.primaryText)
                    Spacer()
                    if isLoadingBills {
                        ProgressView()
                    }
                }

                if bills.isEmpty {
                    Text("暂无消费记录")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(GlassPalette.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 12)
                } else {
                    ForEach(bills.prefix(8), id: \.safeId) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.dname ?? "用水消费")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(GlassPalette.primaryText)
                                    .lineLimit(1)
                                if let ts = item.ctime, ts > 0 {
                                    Text(formatTimestamp(ts))
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(GlassPalette.secondaryText)
                                }
                            }
                            Spacer()
                            Text(String(format: "¥ %.2f", item.money ?? 0))
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundStyle(GlassPalette.primaryText)
                        }
                        if item.safeId != bills.prefix(8).last?.safeId {
                            Divider()
                        }
                    }
                }
            }
        }
    }

    private var logoutButton: some View {
        Button {
            Task { await store.logout() }
        } label: {
            Text("退出登录")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color(red: 196 / 255, green: 55 / 255, blue: 61 / 255))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.85), lineWidth: 1)
                )
        }
        .buttonStyle(GlassPressButtonStyle())
    }

    private func loadBills() async {
        isLoadingBills = true
        defer { isLoadingBills = false }
        if let fetched = try? await ApiClient.shared.fetchBills(page: 1, size: 10) {
            self.bills = fetched
        }
    }

    private func formatTimestamp(_ raw: Int64) -> String {
        let seconds = raw > 10_000_000_000 ? Double(raw) / 1000.0 : Double(raw)
        let date = Date(timeIntervalSince1970: seconds)
        let fmt = DateFormatter()
        fmt.dateFormat = "MM-dd HH:mm"
        return fmt.string(from: date)
    }
}
