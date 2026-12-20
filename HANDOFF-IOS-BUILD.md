# HANDOFF：OpenCode iOS 构建（构建环境信息）

> 更新时间：2026-12-20。随仓库公开；本文件只记录构建环境，不含设备与账号信息。

## 一、本机 iOS 构建环境（已就绪，可直接用）

- 仓库：`/Users/bruce/code/opencode-mobile`（dev 分支），Xcode 27.3，Metal 工具链已装
- 手机：**Bruce iPhone 18 Pro Max**，UDID `<你的手机UDID>`（已配对）
- 签名适配（本地已改 8 个文件，勿还原）：Team `D7A8G8U3NT`（深圳红薯科技），
  Bundle ID `com.sweetpt.opencode.*`，App Group `group.com.sweetpt.opencode`，
  Keychain 组同步（改动：`Project.swift`、4 个 `.entitlements`、`AppGroup.swift`、
  `SessionDirectory.swift`、`NotificationKeyStore.swift`）
- **构建命令（验证可用）**：
  ```sh
  cd /Users/bruce/code/opencode-mobile/ios
  xcodebuild -project OpenCode.xcodeproj -scheme OpenCode -configuration Debug \
    -destination 'id=<你的手机UDID>' -allowProvisioningUpdates \
    -skipMacroValidation -skipPackagePluginValidation -derivedDataPath build/device build
  ```
  （`-skipMacroValidation` 必须带，TCA 宏需要；首次构建需先 `./scripts/ensure-project.sh` 生成工程）
- **安装 + 启动**：
  ```sh
  xcrun devicectl device install app --device <你的手机UDID> \
    build/device/Build/Products/Debug-iphoneos/OpenCode.app
  xcrun devicectl device process launch --device <你的手机UDID> com.sweetpt.opencode
  ```
- 版本号固定为 `9.0.0 (37)`，本地重编译不会变化；确认是否最新靠安装时间和安装动作。
- **一键更新+编译+装机：`../update.sh`**（`--skip-sync` 跳过官方同步；手机 UDID 从本地 `.local-udid` 读取，不入库）
