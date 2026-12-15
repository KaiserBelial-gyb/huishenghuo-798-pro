import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack(alignment: .bottom) {
            LiquidGlassBackground()

            Group {
                switch store.selectedTab {
                case .home:
                    HomeView()
                case .nfc:
                    NFCReaderView()
                case .me:
                    MeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            floatingDockBar
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
        }
        .overlay(alignment: .top) {
            if let message = store.bannerMessage {
                Text(message)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(GlassPalette.primaryText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(
                        Capsule().stroke(Color.white.opacity(0.85), lineWidth: 1)
                    )
                    .shadow(color: GlassPalette.cardShadow, radius: 10, x: 0, y: 5)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onTapGesture {
                        withAnimation { store.bannerMessage = nil }
                    }
                    .task(id: message) {
                        try? await Task.sleep(nanoseconds: 3_000_000_000)
                        if store.bannerMessage == message {
                            withAnimation { store.bannerMessage = nil }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.8), value: store.bannerMessage)
        .fullScreenCover(isPresented: $store.showScanner) {
            QRScannerView { scannedID in
                store.showScanner = false
                store.activeDeviceID = scannedID
            }
        }
        .sheet(isPresented: $store.showLoginSheet) {
            LoginView()
                .environmentObject(store)
        }
        .sheet(
            isPresented: Binding(
                get: { store.activeDeviceID != nil },
                set: { if !$0 { store.activeDeviceID = nil } }
            )
        ) {
            if let did = store.activeDeviceID {
                DeviceDetailView(deviceID: did)
                    .environmentObject(store)
            }
        }
    }

    private var floatingDockBar: some View {
        HStack(spacing: 8) {
            dockItem(tab: .home, title: "首页", icon: "drop.fill")
            dockItem(tab: .nfc, title: "贴一贴", icon: "wave.3.right")
            dockItem(tab: .me, title: "我的", icon: "person.fill")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(Color.white.opacity(0.66))
            }
        )
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.95), Color.white.opacity(0.42)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.1
                )
        )
        .shadow(color: GlassPalette.cardShadow, radius: 16, x: 0, y: 8)
    }

    private func dockItem(tab: MainTab, title: String, icon: String) -> some View {
        let active = store.selectedTab == tab
        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                store.selectedTab = tab
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
            }
            .foregroundStyle(active ? .white : GlassPalette.secondaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(
                Group {
                    if active {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: GlassPalette.accentBlue.opacity(0.32), radius: 8, x: 0, y: 4)
                    } else {
                        Color.clear
                    }
                }
            )
        }
        .buttonStyle(GlassPressButtonStyle())
    }
}
