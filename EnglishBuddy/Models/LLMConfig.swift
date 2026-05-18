import Foundation

/// LLM 配置文件
/// 保存在 ~/.englishbuddy/config.json，不加入 git 管理
struct LLMConfig: Codable {
    let baseURL: String
    let apiKey: String

    static var userConfigPath: URL {
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        return homeDir.appendingPathComponent(".englishbuddy/config.json")
    }

    static func load() throws -> LLMConfig {
        let path = userConfigPath

        guard FileManager.default.fileExists(atPath: path.path) else {
            throw ConfigError.fileNotFound
        }

        let data = try Data(contentsOf: path)
        let config = try JSONDecoder().decode(LLMConfig.self, from: data)

        guard !config.apiKey.isEmpty else {
            throw ConfigError.invalidConfig
        }

        return config
    }
}

enum ConfigError: Error, LocalizedError {
    case fileNotFound
    case invalidConfig

    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "配置文件未找到。请创建 ~/.englishbuddy/config.json"
        case .invalidConfig:
            return "配置文件格式错误或 API Key 为空"
        }
    }
}