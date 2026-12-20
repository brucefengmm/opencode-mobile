#!/bin/bash
# update.sh — 同步官方 OpenCode 更新 → 编译 → 装机到你的 iPhone
#
# 用法：
#   ./update.sh               # 同步官方更新 + 编译 + 装机
#   ./update.sh --skip-sync   # 跳过同步，只编译装机
#
# 手机 UDID 从仓库根目录的 .local-udid 读取（该文件已被 git 本地排除，不入库）。
set -euo pipefail
cd "$(dirname "$0")"

SKIP_SYNC=0
case "${1:-}" in
  --skip-sync) SKIP_SYNC=1 ;;
  "") ;;
  *) echo "用法: ./update.sh [--skip-sync]"; exit 1 ;;
esac

# 0. 手机 UDID（本地文件，不入库）
UDID_FILE=.local-udid
if [ ! -s "$UDID_FILE" ]; then
  echo "❌ 找不到 $UDID_FILE。把手机 UDID 写进去（一行），或运行："
  echo "   xcrun devicectl list devices   # 查看你 iPhone 的 Identifier"
  exit 1
fi
UDID=$(tr -d '[:space:]' < "$UDID_FILE")

# 1. 同步官方（upstream）更新
if [ "$SKIP_SYNC" -eq 0 ]; then
  echo "== 1/3 拉取并合并官方更新 =="
  git fetch upstream
  if git merge-base --is-ancestor upstream/dev dev; then
    echo "   已是最新，无需合并"
  else
    if git merge upstream/dev; then
      echo "   合并完成。记得 git push 同步到你的仓库"
    else
      echo ""
      echo "❌ 合并冲突。处理建议："
      echo "   - 这 8 个文件冲突时保留\"你的\"版本（签名适配，勿丢）："
      echo "     Project.swift、4 个 .entitlements、AppGroup.swift、"
      echo "     SessionDirectory.swift、NotificationKeyStore.swift"
      echo "   - 解决后：git add -A && git commit，然后重新运行 ./update.sh --skip-sync"
      exit 1
    fi
  fi
else
  echo "== 1/3 跳过同步 =="
fi

# 2. 生成/校验工程并编译
echo "== 2/3 编译（增量，首次全量较久）=="
cd ios
./scripts/ensure-project.sh
xcodebuild -project OpenCode.xcodeproj -scheme OpenCode -configuration Debug \
  -destination "id=$UDID" -allowProvisioningUpdates \
  -skipMacroValidation -skipPackagePluginValidation \
  -derivedDataPath build/device build

# 3. 安装并启动
echo "== 3/3 安装到手机 =="
xcrun devicectl device install app --device "$UDID" \
  build/device/Build/Products/Debug-iphoneos/OpenCode.app
xcrun devicectl device process launch --device "$UDID" com.sweetpt.opencode

echo ""
echo "✅ 完成：手机上已是最新构建"
