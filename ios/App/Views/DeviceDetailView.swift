import SwiftUI
import UIKit

struct DeviceDetailView: View {
    let deviceID: String

    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var detail: DeviceDetailData?
    @State private var selectedPayType: Int = 91
    @State private var isLoading = true
    @State private var isOperating = false
    @State private var errorMessage: String?

    private var device: DeviceInfo? {
        detail?.device ?? store.favorites.first(where: { $0.id == deviceID })
    }

    private var isFavorite: Bool {
        store.favorites.contains(where: { $0.id == deviceID })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        if isLoading && detail == nil {
                            LiquidGlassCard {
                                VStack(spacing: 12) {
                                    ProgressView()
                                    Text("正在获取设备状态…")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(GlassPalette.secondaryText)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                            }
                        } else {
                            deviceSummaryCard
                            if let payItems = detail?.payItems, !payItems.isEmpty {
                                payMethodCard(payItems)
                            }
                            actionButtons
                        }

                        if let err = errorMessage {
                            LiquidGlassCard(cornerRadius: 16, padding: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(.orange)
                                    Text(err)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(GlassPalette.primaryText)
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("设备控制")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await toggleFavorite() }
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .foregroundStyle(isFavorite ? .orange : GlassPalette.accentBlue)
                    }
                }
            }
            .task {
                await loadDetail()
            }
        }
    }

    private var deviceSummaryCard: some View {
        LiquidGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(device?.name ?? "设备 \(deviceID)")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(GlassPalette.primaryText)

                        let status = device?.statusLabel ?? "未知"
                        HStack(spacing: 6) {
                            Circle()
                                .fill(GlassPalette.statusColor(status))
                                .frame(width: 7, height: 7)
                            Text(status)
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundStyle(GlassPalette.statusColor(status))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(GlassPalette.statusBackground(status), in: Capsule())
                    }

                    Spacer()

                    Button {
                        Task { await loadDetail() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(GlassPalette.accentBlue)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.65), in: Circle())
                    }
                }

                if let addr = device?.addr?.fullAddress, !addr.isEmpty {
                    Label(addr, systemImage: "mappin.and.ellipse")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(GlassPalette.secondaryText)
                }

                if let total = detail?.wallet?.total {
                    Divider()
                    HStack {
                        Text("当前余额")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundStyle(GlassPalette.secondaryText)
                        Spacer()
                        Text(String(format: "¥ %.2f", total))
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(GlassPalette.primaryText)
                    }
                }
            }
        }
    }

    private func payMethodCard(_ items: [PayItemInfo]) -> some View {
        LiquidGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("扣费方式")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(GlassPalette.primaryText)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 10)], spacing: 10) {
                    ForEach(items) { item in
                        let selected = selectedPayType == item.type
                        Button {
                            selectedPayType = item.type
                        } label: {
                            Text(item.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(selected ? .white : GlassPalette.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(selected ? GlassPalette.accentBlue : Color.white.opacity(0.75))
                                )
                        }
                        .buttonStyle(GlassPressButtonStyle())
                    }
                }
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            let running = device?.isRunning ?? false
            Button {
                Task { await triggerWaterAction(stop: running) }
            } label: {
                HStack(spacing: 8) {
                    if isOperating {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: running ? "stop.fill" : "drop.fill")
                    }
                    Text(running ? "结束用水" : "开始用水")
                        .font(.system(size: 17, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: running
                                    ? [Color.orange, Color.red.opacity(0.88)]
                                    : [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: (running ? Color.orange : GlassPalette.accentBlue).opacity(0.30), radius: 12, x: 0, y: 6)
            }
            .disabled(isOperating)
            .buttonStyle(GlassPressButtonStyle())

            Button {
                openOfficialApp()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.up.right.square")
                    Text("在官方「慧生活798」打开")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(GlassPalette.accentBlue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.85), lineWidth: 1)
                )
            }
            .buttonStyle(GlassPressButtonStyle())
        }
    }

    private func loadDetail() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let fetched = try await ApiClient.shared.fetchDeviceDetail(did: deviceID)
            self.detail = fetched
            if let firstPay = fetched.payItems?.first?.type {
                self.selectedPayType = firstPay
            }
            if let dev = fetched.device {
                store.updateDeviceInList(dev)
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    private func triggerWaterAction(stop: Bool) async {
        isOperating = true
        errorMessage = nil
        defer { isOperating = false }
        do {
            if stop {
                try await ApiClient.shared.stopDevice(did: deviceID)
            } else {
                try await ApiClient.shared.startDevice(did: deviceID, payType: selectedPayType)
            }
            await loadDetail()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    private func toggleFavorite() async {
        do {
            try await ApiClient.shared.setFavorite(did: deviceID, remove: isFavorite)
            await store.refreshMaster()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    private func openOfficialApp() {
        let encoded = deviceID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? deviceID
        guard let url = URL(string: "ilife798s://i/device/nav?id=\(encoded)") else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            errorMessage = "未检测到官方「慧生活798」客户端"
        }
    }
}
