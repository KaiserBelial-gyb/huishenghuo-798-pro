import CoreNFC
import SwiftUI

struct NFCReaderView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var reader = NFCScannerCoordinator()
    @State private var pulse = false

    var body: some View {
        VStack {
            Spacer()

            LiquidGlassCard(cornerRadius: 30, padding: 28) {
                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(GlassPalette.accentBlue.opacity(0.16))
                            .frame(width: 118, height: 118)
                            .scaleEffect(pulse ? 1.07 : 0.96)
                            .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)

                        Circle()
                            .fill(Color.white.opacity(0.92))
                            .frame(width: 86, height: 86)
                            .shadow(color: GlassPalette.accentBlue.opacity(0.14), radius: 10, x: 0, y: 4)

                        Image(systemName: "wave.3.right")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(GlassPalette.accentBlue)
                    }
                    .padding(.top, 6)

                    Text("靠近饮水机")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(GlassPalette.primaryText)

                    Text("手机顶部贴近识别区")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(GlassPalette.secondaryText)

                    Button {
                        startNFC()
                    } label: {
                        Text(reader.isScanning ? "正在感应…" : "开始贴一贴")
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule().fill(
                                    LinearGradient(
                                        colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            )
                            .shadow(color: GlassPalette.accentBlue.opacity(0.28), radius: 10, x: 0, y: 5)
                    }
                    .buttonStyle(GlassPressButtonStyle())
                    .padding(.top, 6)

                    if let status = reader.statusMessage {
                        Text(status)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(GlassPalette.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .padding(.bottom, 86)
        .onAppear {
            pulse = true
        }
    }

    private func startNFC() {
        guard store.isLoggedIn else {
            store.showLoginSheet = true
            return
        }
        reader.beginScan { raw in
            if let did = ApiClient.extractDeviceID(from: raw) {
                store.activeDeviceID = did
            } else {
                store.bannerMessage = "未从标签中识别到设备编号"
            }
        }
    }
}

private final class NFCScannerCoordinator: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    @Published var isScanning = false
    @Published var statusMessage: String?

    private var session: NFCNDEFReaderSession?
    private var onPayload: ((String) -> Void)?

    func beginScan(onPayload: @escaping (String) -> Void) {
        guard NFCNDEFReaderSession.readingAvailable else {
            statusMessage = "当前设备不支持 NFC 感应"
            return
        }
        self.onPayload = onPayload
        self.statusMessage = nil
        let nfcSession = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: true)
        nfcSession.alertMessage = "请将手机顶部贴近饮水机 NFC 感应区"
        self.session = nfcSession
        self.isScanning = true
        nfcSession.begin()
    }

    func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {}

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            self.isScanning = false
            self.session = nil
            let nsErr = error as NSError
            if nsErr.code != NFCReaderError.readerSessionInvalidationErrorUserCanceled.rawValue &&
                nsErr.code != NFCReaderError.readerSessionInvalidationErrorFirstNDEFTagRead.rawValue {
                self.statusMessage = error.localizedDescription
            }
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        var found: String?
        for message in messages {
            for record in message.records {
                if let uri = record.wellKnownTypeURIPayload()?.absoluteString, !uri.isEmpty {
                    found = uri
                    break
                }
                let text = record.wellKnownTypeTextPayload().0
                if let text, !text.isEmpty {
                    found = text
                    break
                }
                if let raw = String(data: record.payload, encoding: .utf8), !raw.isEmpty {
                    found = raw
                    break
                }
            }
            if found != nil { break }
        }

        DispatchQueue.main.async {
            self.isScanning = false
            if let found {
                self.onPayload?(found)
            } else {
                self.statusMessage = "标签无有效数据"
            }
        }
    }
}
