import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var useTokenMode = false
    @State private var phone = ""
    @State private var captchaCode = ""
    @State private var smsCode = ""
    @State private var captchaSeed = Double.random(in: 0.0001...0.9999)
    @State private var captchaImage: UIImage?
    @State private var manualToken = ""

    @State private var countdown = 0
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        VStack(spacing: 6) {
                            Text("惠生活798 Pro")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(GlassPalette.primaryText)
                            Picker("登录方式", selection: $useTokenMode) {
                                Text("手机验证码").tag(false)
                                Text("Token 导入").tag(true)
                            }
                            .pickerStyle(.segmented)
                            .padding(.top, 8)
                        }
                        .padding(.top, 8)

                        if useTokenMode {
                            tokenLoginCard
                        } else {
                            phoneLoginCard
                        }

                        if let err = errorMessage {
                            Text(err)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .task {
                await reloadCaptcha()
            }
        }
    }

    private var phoneLoginCard: some View {
        LiquidGlassCard {
            VStack(spacing: 14) {
                styledField(title: "手机号", text: $phone, keyboard: .phonePad)

                HStack(spacing: 10) {
                    styledField(title: "图形验证码", text: $captchaCode, keyboard: .asciiCapable)
                    Button {
                        Task { await reloadCaptcha() }
                    } label: {
                        Group {
                            if let img = captchaImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                ProgressView()
                            }
                        }
                        .frame(width: 108, height: 44)
                        .background(Color.white.opacity(0.85), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                HStack(spacing: 10) {
                    styledField(title: "短信验证码", text: $smsCode, keyboard: .numberPad)
                    Button {
                        Task { await sendSMS() }
                    } label: {
                        Text(countdown > 0 ? "\(countdown)s" : "获取验证码")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 108, height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(countdown > 0 ? Color.gray.opacity(0.6) : GlassPalette.accentBlue)
                            )
                    }
                    .disabled(countdown > 0 || isSubmitting)
                }

                Button {
                    Task { await submitPhoneLogin() }
                } label: {
                    HStack {
                        if isSubmitting {
                            ProgressView().tint(.white)
                        }
                        Text("登录")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                }
                .disabled(isSubmitting)
                .buttonStyle(GlassPressButtonStyle())
            }
        }
    }

    private var tokenLoginCard: some View {
        LiquidGlassCard {
            VStack(spacing: 14) {
                styledField(title: "粘贴 Authorization Token", text: $manualToken, keyboard: .asciiCapable)

                Button {
                    Task { await submitTokenLogin() }
                } label: {
                    HStack {
                        if isSubmitting {
                            ProgressView().tint(.white)
                        }
                        Text("验证并登录")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [GlassPalette.accentBlue, GlassPalette.accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                }
                .disabled(isSubmitting)
                .buttonStyle(GlassPressButtonStyle())
            }
        }
    }

    private func styledField(title: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        TextField(title, text: text)
            .keyboardType(keyboard)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(Color.white.opacity(0.86), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(0.95), lineWidth: 1)
            )
    }

    private func reloadCaptcha() async {
        captchaSeed = Double.random(in: 0.0001...0.9999)
        if let data = try? await ApiClient.shared.fetchCaptchaImageData(seed: captchaSeed),
           let img = UIImage(data: data) {
            self.captchaImage = img
        }
    }

    private func sendSMS() async {
        let p = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = captchaCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard p.count >= 11 else {
            errorMessage = "请输入 11 位手机号"
            return
        }
        guard !c.isEmpty else {
            errorMessage = "请输入图形验证码"
            return
        }
        errorMessage = nil
        do {
            try await ApiClient.shared.sendLoginSMS(phone: p, captchaCode: c, seed: captchaSeed)
            countdown = 60
            Task {
                while countdown > 0 {
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    if countdown > 0 { countdown -= 1 }
                }
            }
        } catch {
            errorMessage = error.localizedDescription
            await reloadCaptcha()
        }
    }

    private func submitPhoneLogin() async {
        let p = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let code = smsCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !p.isEmpty, !code.isEmpty else {
            errorMessage = "请填写手机号与短信验证码"
            return
        }
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }
        do {
            let loginData = try await ApiClient.shared.loginWithPhone(phone: p, smsCode: code)
            guard let tok = loginData.al?.token, !tok.isEmpty else {
                errorMessage = "未获取到登录 Token"
                return
            }
            await store.applyLogin(token: tok, uid: loginData.al?.uid)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func submitTokenLogin() async {
        let tok = manualToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !tok.isEmpty else {
            errorMessage = "请输入 Token"
            return
        }
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }
        await store.applyLogin(token: tok, uid: nil)
        dismiss()
    }
}
