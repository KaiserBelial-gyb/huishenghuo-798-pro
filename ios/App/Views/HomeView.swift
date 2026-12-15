import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showManualInput = false
    @State private var manualDeviceText = ""

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerBar
                    heroScanCard
                    favoriteSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 108)
            }
            .refreshable {
                await store.refreshMaster()
            }
            .navigationBarHidden(true)
            .alert("输入设备号", isPresented: $showManualInput) {
                TextField("设备 ID 或二维码链接", text: $manualDeviceText)
                Button("取消", role: .cancel) { manualDeviceText = "" }
                Button("打开") {
                    if let parsed = ApiClient.extractDeviceID(from: manualDeviceText) {
                        manualDeviceText = ""
                        if store.isLoggedIn {
                            store.activeDeviceID = parsed
                        } else {
                            store.showLoginSheet = true
                        }
                    } else {
                        store.bannerMessage = "未识别到有效设备号"
                    }
                }
            }
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("惠生活798 Pro")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(GlassPalette.primaryText)
                if let name = store.user?.name, !name.isEmpty {
                    Text(name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(GlassPalette.secondaryText)
                }
            }
            Spacer()
            if store.isLoggedIn {
                Button {
                    Task { await store.refreshMaster() }
                } label: {
                    Group {
                        if store.isLoadingMaster {
                            ProgressView()
                                .tint(GlassPalette.accentBlue)
                        } else {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(GlassPalette.accentBlue)
                        }
                    }
                    .frame(width: 38, height: 38)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(GlassPressButtonStyle())
            } else {
                Button {
                    store.showLoginSheet = true
                } label: {
                    Text("登录")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        )
                }
                .buttonStyle(GlassPressButtonStyle())
            }
        }
        .padding(.horizontal, 2)
    }

    private var heroScanCard: some View {
        Button {
            if store.isLoggedIn {
                store.showScanner = true
            } else {
                store.showLoginSheet = true
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 50, height: 50)
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("扫一扫")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Text("扫描饮水机二维码即刻取水")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.86))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.85))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 22 / 255, green: 109 / 255, blue: 240 / 255),
                                Color(red: 14 / 255, green: 165 / 255, blue: 233 / 255)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
            .shadow(color: GlassPalette.accentBlue.opacity(0.28), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(GlassPressButtonStyle())
    }

    private var favoriteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("常用设备")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(GlassPalette.primaryText)
                Spacer()
                Button {
                    showManualInput = true
                } label: {
                    Label("手动输入", systemImage: "keyboard")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(GlassPalette.accentBlue)
                }
            }
            .padding(.horizontal, 4)

            if !store.isLoggedIn {
                LiquidGlassCard {
                    VStack(spacing: 12) {
                        Image(systemName: "drop.circle.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(GlassPalette.accentBlue.opacity(0.85))
                        Text("登录后自动同步常用设备")
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundStyle(GlassPalette.primaryText)
                        Button {
                            store.showLoginSheet = true
                        } label: {
                            Text("立即登录")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(GlassPalette.accentBlue))
                        }
                        .buttonStyle(GlassPressButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            } else if store.favorites.isEmpty {
                LiquidGlassCard {
                    VStack(spacing: 10) {
                        Image(systemName: "star.slash")
                            .font(.system(size: 30))
                            .foregroundStyle(GlassPalette.secondaryText)
                        Text("暂无收藏设备")
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundStyle(GlassPalette.primaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                }
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(store.favorites) { device in
                        deviceRowCard(device)
                    }
                }
            }
        }
    }

    private func deviceRowCard(_ device: DeviceInfo) -> some View {
        Button {
            store.activeDeviceID = device.id
        } label: {
            LiquidGlassCard(cornerRadius: 20, padding: 15) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(GlassPalette.accentBlue.opacity(0.11))
                            .frame(width: 44, height: 44)
                        Image(systemName: device.isWaterDevice ? "drop.fill" : "bolt.fill")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(GlassPalette.accentBlue)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(device.name)
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundStyle(GlassPalette.primaryText)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)

                        HStack(spacing: 8) {
                            statusPill(device.statusLabel)
                            Text(device.typeDisplayName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(GlassPalette.secondaryText)
                        }
                    }

                    Spacer(minLength: 6)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GlassPalette.secondaryText.opacity(0.75))
                }
            }
        }
        .buttonStyle(GlassPressButtonStyle())
    }

    private func statusPill(_ status: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(GlassPalette.statusColor(status))
                .frame(width: 6, height: 6)
            Text(status)
                .font(.system(size: 11.5, weight: .bold))
                .foregroundStyle(GlassPalette.statusColor(status))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3.5)
        .background(GlassPalette.statusBackground(status), in: Capsule())
    }
}
