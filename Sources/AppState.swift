import Foundation
import Combine

/// 全局状态：版本列表、当前版本、账号、下载选项
final class AppState: ObservableObject {

    @Published var versions: [String] = [] { didSet { save() } }
    @Published var selected: String = "未选择版本" { didSet { save() } }
    @Published var account: String = "玩家" { didSet { save() } }
    @Published var accountType: String = "离线" { didSet { save() } }
    @Published var downloadType: String = "正式版" { didSet { save() } }
    @Published var loader: String = "原版" { didSet { save() } }

    private let storeKey = "smc_state_v1"

    init() {
        load()
        prepareFolders()
    }

    // MARK: - 本地保存

    private func save() {
        let dict: [String: Any] = [
            "versions": versions,
            "selected": selected,
            "account": account,
            "accountType": accountType,
            "downloadType": downloadType,
            "loader": loader
        ]
        UserDefaults.standard.set(dict, forKey: storeKey)
    }

    private func load() {
        guard let dict = UserDefaults.standard.dictionary(forKey: storeKey) else { return }
        versions = dict["versions"] as? [String] ?? []
        selected = dict["selected"] as? String ?? "未选择版本"
        account = dict["account"] as? String ?? "玩家"
        accountType = dict["accountType"] as? String ?? "离线"
        downloadType = dict["downloadType"] as? String ?? "正式版"
        loader = dict["loader"] as? String ?? "原版"
    }

    // MARK: - 目录

    /// App 沙盒里的 SMC 根目录：Documents/SMC
    var baseURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("SMC", isDirectory: true)
    }

    @discardableResult
    func prepareFolders() -> URL {
        let folders = ["versions", "mods", "resourcepacks", "shaderpacks", "saves", "java", "assets"]
        for name in folders {
            let url = baseURL.appendingPathComponent(name, isDirectory: true)
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return baseURL
    }

    /// 新建一个版本目录，返回是否新建成功
    @discardableResult
    func createVersion(named name: String) -> Bool {
        let dir = baseURL.appendingPathComponent("versions", isDirectory: true)
            .appendingPathComponent(name, isDirectory: true)
        if FileManager.default.fileExists(atPath: dir.path) { return false }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            return true
        } catch {
            return false
        }
    }

    /// 按当前选择拼出版本条目
    func buildVersionItem(name: String) -> String {
        "\(downloadType) / \(loader) / \(name)"
    }

    func addVersion(_ item: String) {
        guard !versions.contains(item) else { return }
        versions.append(item)
        selected = item
    }

    func clearVersions() {
        versions.removeAll()
        selected = "未选择版本"
    }
}