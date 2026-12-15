import Foundation

enum ApiError: LocalizedError {
    case invalidURL
    case network(String)
    case server(Int, String)
    case unauthorized
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "请求地址无效"
        case .network(let msg):
            return "网络异常：\(msg)"
        case .server(_, let msg):
            return msg.isEmpty ? "请求失败，请重试" : msg
        case .unauthorized:
            return "登录状态已失效，请重新登录"
        case .decoding(let msg):
            return "数据解析失败：\(msg)"
        }
    }
}

final class ApiClient {
    static let shared = ApiClient()

    let baseURL = "https://i.ilife798.com"
    private let session: URLSession
    var token: String = ""

    private init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 15
        cfg.timeoutIntervalForResource = 25
        self.session = URLSession(configuration: cfg)
    }

    func captchaURL(seed: Double) -> URL? {
        let ts = Int64(Date().timeIntervalSince1970 * 1000)
        return URL(string: "\(baseURL)/api/v1/captcha/?s=\(seed)&r=\(ts)")
    }

    func fetchCaptchaImageData(seed: Double) async throws -> Data {
        guard let url = captchaURL(seed: seed) else { throw ApiError.invalidURL }
        var req = URLRequest(url: url)
        applyCommonHeaders(&req)
        let (data, _) = try await session.data(for: req)
        return data
    }

    func sendLoginSMS(phone: String, captchaCode: String, seed: Double) async throws {
        struct SmsBody: Encodable {
            let un: String
            let authCode: String
            let s: Double
        }
        let _: EmptyPayload? = try await post(
            path: "/api/v1/acc/login/code",
            body: SmsBody(un: phone, authCode: captchaCode, s: seed)
        )
    }

    func loginWithPhone(phone: String, smsCode: String) async throws -> LoginData {
        struct LoginBody: Encodable {
            let un: String
            let authCode: String
        }
        guard let data: LoginData = try await post(
            path: "/api/v1/acc/login",
            query: [URLQueryItem(name: "sign", value: "")],
            body: LoginBody(un: phone, authCode: smsCode)
        ) else {
            throw ApiError.server(-1, "未返回登录凭证")
        }
        return data
    }

    func checkSession() async throws -> LoginData? {
        try await get(
            path: "/api/v1/acc/stat",
            query: [URLQueryItem(name: "sign", value: "")]
        )
    }

    func fetchMaster() async throws -> MasterData {
        guard let data: MasterData = try await get(
            path: "/api/v1/ui/app/master",
            query: [URLQueryItem(name: "ad", value: "false")]
        ) else {
            throw ApiError.server(-1, "未获取到设备列表")
        }
        return data
    }

    func fetchDeviceDetail(did: String) async throws -> DeviceDetailData {
        guard let data: DeviceDetailData = try await get(
            path: "/api/v1/ui/app/dev/home/1",
            query: [URLQueryItem(name: "did", value: did)]
        ) else {
            throw ApiError.server(-1, "未获取到设备信息")
        }
        return data
    }

    func fetchDeviceStatus(did: String) async throws -> DeviceDetailData? {
        try await get(
            path: "/api/v1/ui/app/dev/status",
            query: [
                URLQueryItem(name: "did", value: did),
                URLQueryItem(name: "more", value: "true")
            ]
        )
    }

    func setFavorite(did: String, remove: Bool) async throws {
        let _: EmptyPayload? = try await get(
            path: "/api/v1/dev/favo",
            query: [
                URLQueryItem(name: "did", value: did),
                URLQueryItem(name: "remove", value: remove ? "1" : "0")
            ]
        )
    }

    func startDevice(did: String, payType: Int) async throws {
        let _: EmptyPayload? = try await get(
            path: "/api/v1/dev/start",
            query: [
                URLQueryItem(name: "did", value: did),
                URLQueryItem(name: "ptype", value: "\(payType)"),
                URLQueryItem(name: "upgrade", value: "false"),
                URLQueryItem(name: "rcp", value: "false"),
                URLQueryItem(name: "sign", value: "")
            ]
        )
    }

    func stopDevice(did: String) async throws {
        let _: EmptyPayload? = try await get(
            path: "/api/v1/dev/end",
            query: [
                URLQueryItem(name: "did", value: did),
                URLQueryItem(name: "rcp", value: "false"),
                URLQueryItem(name: "sign", value: "")
            ]
        )
    }

    func fetchWallets() async throws -> [WalletInfo] {
        (try await get(path: "/api/v1/acc/wallet/owner")) ?? []
    }

    func fetchBills(page: Int = 1, size: Int = 20) async throws -> [BillItem] {
        (try await get(
            path: "/api/v1/bill/lst-owner",
            query: [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "size", value: "\(size)")
            ]
        )) ?? []
    }

    func logout() async {
        let _: EmptyPayload? = try? await get(path: "/api/v1/acc/logout")
    }

    // MARK: - QR / NFC Payload Parser
    static func extractDeviceID(from raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let comps = URLComponents(string: trimmed), let items = comps.queryItems {
            if let id = items.first(where: { $0.name == "id" || $0.name == "did" || $0.name == "q" })?.value,
               !id.isEmpty {
                return id
            }
        }
        if trimmed.range(of: #"^[A-Za-z0-9_.:-]{4,128}$"#, options: .regularExpression) != nil {
            return trimmed
        }
        return nil
    }

    // MARK: - Core HTTP
    private func applyCommonHeaders(_ req: inout URLRequest) {
        req.setValue("1,1", forHTTPHeaderField: "ApplicationType")
        req.setValue("990002", forHTTPHeaderField: "VersionCode")
        req.setValue("iOS_ilife798_990002", forHTTPHeaderField: "User-Agent")
        if !token.isEmpty {
            req.setValue(token, forHTTPHeaderField: "Authorization")
        }
    }

    private func get<T: Decodable>(path: String, query: [URLQueryItem] = []) async throws -> T? {
        guard var comps = URLComponents(string: baseURL + path) else { throw ApiError.invalidURL }
        if !query.isEmpty {
            comps.queryItems = query
        }
        guard let url = comps.url else { throw ApiError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        applyCommonHeaders(&req)
        return try await execute(req)
    }

    private func post<Body: Encodable, T: Decodable>(path: String, query: [URLQueryItem] = [], body: Body) async throws -> T? {
        guard var comps = URLComponents(string: baseURL + path) else { throw ApiError.invalidURL }
        if !query.isEmpty {
            comps.queryItems = query
        }
        guard let url = comps.url else { throw ApiError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        applyCommonHeaders(&req)
        req.httpBody = try JSONEncoder().encode(body)
        return try await execute(req)
    }

    private func execute<T: Decodable>(_ req: URLRequest) async throws -> T? {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            throw ApiError.network(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse, http.statusCode == 401 {
            throw ApiError.unauthorized
        }

        do {
            let envelope = try JSONDecoder().decode(BaseResponse<T>.self, from: data)
            if envelope.code == 401 || envelope.code == -99 {
                throw ApiError.unauthorized
            }
            if !envelope.isSuccess {
                throw ApiError.server(envelope.code ?? -1, envelope.msg ?? "请求失败")
            }
            return envelope.data
        } catch let apiErr as ApiError {
            throw apiErr
        } catch {
            if let fallback = try? JSONDecoder().decode(BaseResponse<EmptyPayload>.self, from: data) {
                if fallback.code == 401 || fallback.code == -99 {
                    throw ApiError.unauthorized
                }
                if !fallback.isSuccess {
                    throw ApiError.server(fallback.code ?? -1, fallback.msg ?? "请求失败")
                }
                return nil
            }
            throw ApiError.decoding(error.localizedDescription)
        }
    }
}
