# SMC 苹果版（iOS）

SMC —— Minecraft 启动器的苹果版源码。用 GitHub 的免费 macOS 云端电脑自动编译出 `SMC.ipa`，不需要自己有苹果电脑。

## 怎么上传、怎么出 ipa

1. 打开 github.com，登录后点右上角 **+ → New repository**。
2. 仓库名随便（比如 `SMC-iOS`），选 **Public**，点 **Create repository**。
3. 在新仓库页面点 **uploading an existing file**（或 Add file → Upload files）。
4. 把这个文件夹里的**全部内容**拖进去上传：
   - `Sources/`（3 个 Swift 文件 + 图标 AppIcon）
   - `project.yml`
   - `.github/`（里面有 `workflows/build.yml`，就是自动编译脚本，别漏）
   - `README.md`
5. 点 **Commit changes**。
6. 上传完会自动开始编译：点仓库上方的 **Actions** → 点 **Build SMC.ipa** → 等它变绿（约 3～5 分钟）。
7. 点进这次运行，最下面 **Artifacts** 里下载 **SMC-ipa**，解压出 `SMC.ipa`。
8. 在 Windows 上用 **Sideloadly**（sideloadly.io）或 **爱思助手**，连上 iPhone，用你的 Apple ID 给 `SMC.ipa` 签名安装（免费签名 7 天，到期重签一次）。

## 如果 Actions 没自动跑

点 **Actions → Build SMC.ipa → Run workflow → Run workflow** 手动跑一次。

## 里面是什么

- `Sources/SMCApp.swift`、`AppState.swift`、`ContentView.swift`：SMC 的 SwiftUI 源码（5 个页签：首页 / 版本 / 下载 / 登录 / 设置）
- `Sources/Assets.xcassets`：App 图标（猫耳少年）
- `project.yml`：XcodeGen 工程描述，反正 Actions 里会自动装 XcodeGen 生成 Xcode 工程
- `.github/workflows/build.yml`：自动编译打包脚本（macOS 云端 + Xcode）