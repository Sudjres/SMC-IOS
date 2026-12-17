import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var toast: String?

    var body: some View {
        TabView {
            HomeView(toast: $toast)
                .tabItem { Label("首页", systemImage: "house.fill") }

            VersionsView(toast: $toast)
                .tabItem { Label("版本", systemImage: "shippingbox.fill") }

            DownloadView(toast: $toast)
                .tabItem { Label("下载", systemImage: "arrow.down.circle.fill") }

            LoginView(toast: $toast)
                .tabItem { Label("登录", systemImage: "person.crop.circle.fill") }

            SettingsView(toast: $toast)
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
        }
        .tint(.blue)
        .overlay(alignment: .bottom) {
            if let text = toast {
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.black.opacity(0.82)))
                    .padding(.bottom, 70)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.2), value: toast)
    }
}

// MARK: - 首页

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @Binding var toast: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("欢迎使用 Minecraft 启动器")
                        .font(.title3.weight(.semibold))
                    Text("苹果版 · 原生应用")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 12) {
                        infoRow("账号", "\(state.account)（\(state.accountType)）")
                        Divider()
                        infoRow("当前版本", state.selected)
                        Divider()
                        infoRow("游戏目录", "SMC/versions …")
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemGroupedBackground)))

                    Button {
                        if state.versions.isEmpty {
                            show("无法启动，请先下载版本")
                        } else {
                            show("准备启动：\(state.selected)")
                        }
                    } label: {
                        Text("启动游戏")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)

                    NavigationLink {
                        VersionsView(toast: $toast)
                    } label: {
                        Text("查看版本列表")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)

                    NavigationLink {
                        DownloadView(toast: $toast)
                    } label: {
                        Text("下载新版本")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("SMC")
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .multilineTextAlignment(.trailing)
        }
    }

    private func show(_ text: String) {
        toast = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if toast == text { toast = nil }
        }
    }
}

// MARK: - 版本

struct VersionsView: View {
    @EnvironmentObject var state: AppState
    @Binding var toast: String?

    var body: some View {
        NavigationStack {
            List {
                if state.versions.isEmpty {
                    Text("还没有任何版本，先去「下载」里建一个")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(state.versions, id: \.self) { item in
                        HStack {
                            Text(item)
                                .font(.subheadline)
                            Spacer()
                            if item == state.selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            state.selected = item
                            toast = "已选择：\(item)"
                        }
                    }
                }
            }
            .navigationTitle("查看版本")
        }
    }
}

// MARK: - 下载

struct DownloadView: View {
    @EnvironmentObject var state: AppState
    @Binding var toast: String?
    @State private var name: String = "1.21.4-原版"

    private let types = ["远古版", "测试版", "正式版"]
    private let loaders = ["原版", "Forge", "Fabric"]

    var body: some View {
        NavigationStack {
            Form {
                Section("版本类型") {
                    Picker("版本类型", selection: $state.downloadType) {
                        ForEach(types, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("加载器") {
                    Picker("加载器", selection: $state.loader) {
                        ForEach(loaders, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("版本名称") {
                    TextField("例如 1.21.4-原版", text: $name)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                Section {
                    Button {
                        download()
                    } label: {
                        Text("立即下载")
                            .frame(maxWidth: .infinity)
                    }
                } footer: {
                    Text("正在下载中，请勿关闭 SMC")
                }
            }
            .navigationTitle("下载游戏")
        }
    }

    private func download() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            toast = "名称不能为空"
            return
        }
        let item = state.buildVersionItem(name: trimmed)
        guard !state.versions.contains(item) else {
            toast = "不能重名，换一个名称"
            return
        }
        state.createVersion(named: trimmed)
        state.addVersion(item)
        toast = "已创建：\(item)"
    }
}

// MARK: - 登录

struct LoginView: View {
    @EnvironmentObject var state: AppState
    @Binding var toast: String?
    @State private var userName: String = ""
    @State private var password: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("用户名") {
                    TextField("输入你的名字", text: $userName)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                Section("密码（离线登录可留空）") {
                    SecureField("••••••", text: $password)
                }

                Section {
                    Button("离线登录") {
                        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            toast = "请填写名字"
                            return
                        }
                        state.account = trimmed
                        state.accountType = "离线"
                        toast = "离线登录成功：\(trimmed)"
                    }

                    Button("Microsoft 正版登录") {
                        toast = "正版登录需要接入微软 OAuth，暂未实现"
                    }
                }
            }
            .navigationTitle("登录")
        }
    }
}

// MARK: - 设置

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Binding var toast: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("数据") {
                    LabeledContent("版本数量", value: "\(state.versions.count)")
                    LabeledContent("当前版本", value: state.selected)
                    LabeledContent("目录", value: "Documents/SMC")
                }

                Section {
                    Button("打开 SMC 目录") {
                        UIPasteboard.general.string = state.baseURL.path
                        toast = "路径已复制：\(state.baseURL.path)"
                    }

                    Button("清空版本列表", role: .destructive) {
                        state.clearVersions()
                        toast = "已清空版本列表"
                    }
                }

                Section("关于") {
                    LabeledContent("应用", value: "SMC 启动器")
                    LabeledContent("版本", value: "1.0")
                    LabeledContent("平台", value: "iOS 16+")
                }
            }
            .navigationTitle("设置")
        }
    }
}

#Preview {
    ContentView().environmentObject(AppState())
}