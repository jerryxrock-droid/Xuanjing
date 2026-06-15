#!/bin/bash
# 下载 RWS 塔罗牌图像到 Xuanjing 项目
# 运行方式: chmod +x download_tarot_images.sh && ./download_tarot_images.sh

ASSETS_DIR="/Users/jerry/IOS_App/Xuanjing/Xuanjing/Resources/Assets.xcassets"
TAROT_CARDS_DIR="$ASSETS_DIR/TarotCards.imageset"

echo "开始下载 RWS 塔罗牌图像..."

# RWS 图像在 Wikimedia Commons 的基础 URL
BASE_URL="https://upload.wikimedia.org/wikipedia/commons/thumb/"

# 大阿尔卡纳图像映射 (ID: 0-21)
declare -A MAJOR_ARCANA=(
  ["0"]="9/90/RWS_Tarot_00_Fool.jpg/300px-RWS_Tarot_00_Fool.jpg"
  ["1"]="d/de/RWS_Tarot_01_Magician.jpg/300px-RWS_Tarot_01_Magician.jpg"
  ["2"]="8/80/RWS_Tarot_02_High_Priestess.jpg/300px-RWS_Tarot_02_High_Priestess.jpg"
  ["3"]="d/d2/RWS_Tarot_03_Empress.jpg/300px-RWS_Tarot_03_Empress.jpg"
  ["4"]="c/c3/RWS_Tarot_04_Emperor.jpg/300px-RWS_Tarot_04_Emperor.jpg"
  ["5"]="4/4d/RWS_Tarot_05_Hierophant.jpg/300px-RWS_Tarot_05_Hierophant.jpg"
  ["6"]="3/3a/RWS_Tarot_06_Lovers.jpg/300px-RWS_Tarot_06_Lovers.jpg"
  ["7"]="9/9d/RWS_Tarot_07_Chariot.jpg/300px-RWS_Tarot_07_Chariot.jpg"
  ["8"]="f/f5/RWS_Tarot_08_Strength.jpg/300px-RWS_Tarot_08_Strength.jpg"
  ["9"]="e/e0/RWS_Tarot_09_Hermit.jpg/300px-RWS_Tarot_09_Hermit.jpg"
  ["10"]="2/2f/RWS_Tarot_10_Wheel_of_Fortune.jpg/300px-RWS_Tarot_10_Wheel_of_Fortune.jpg"
  ["11"]="e/e2/RWS_Tarot_11_Justice.jpg/300px-RWS_Tarot_11_Justice.jpg"
  ["12"]="4/47/RWS_Tarot_12_Hanged_Man.jpg/300px-RWS_Tarot_12_Hanged_Man.jpg"
  ["13"]="d/d7/RWS_Tarot_13_Death.jpg/300px-RWS_Tarot_13_Death.jpg"
  ["14"]="4/48/RWS_Tarot_14_Temperance.jpg/300px-RWS_Tarot_14_Temperance.jpg"
  ["15"]="1/16/RWS_Tarot_15_Devil.jpg/300px-RWS_Tarot_15_Devil.jpg"
  ["16"]="5/53/RWS_Tarot_16_Tower.jpg/300px-RWS_Tarot_16_Tower.jpg"
  ["17"]="d/db/RWS_Tarot_17_Star.jpg/300px-RWS_Tarot_17_Star.jpg"
  ["18"]="7/7f/RWS_Tarot_18_Moon.jpg/300px-RWS_Tarot_18_Moon.jpg"
  ["19"]="c/c4/RWS_Tarot_19_Sun.jpg/300px-RWS_Tarot_19_Sun.jpg"
  ["20"]="3/36/RWS_Tarot_20_Judgement.jpg/300px-RWS_Tarot_20_Judgement.jpg"
  ["21"]="1/1b/RWS_Tarot_21_World.jpg/300px-RWS_Tarot_21_World.jpg"
)

# 下载大阿尔卡纳图像
for id in "${!MAJOR_ARCANA[@]}"; do
  filename="tarot_${id}.png"
  filepath="$TAROT_CARDS_DIR/$filename"

  if [ -f "$filepath" ]; then
    echo "跳过 (已存在): $filename"
    continue
  fi

  url="${BASE_URL}${MAJOR_ARCANA[$id]}"
  echo "下载: $filename from $url"

  curl -s --connect-timeout 30 -o "$filepath" "$url"

  if [ -f "$filepath" ] && [ -s "$filepath" ]; then
    # 转换为 PNG 如果需要
    if [[ "$filepath" == *.jpg ]]; then
      sips -s format png "$filepath" --out "${filepath%.jpg}.png" 2>/dev/null
      rm "$filepath"
    fi
    echo "完成: $filename"
  else
    echo "失败: $filename"
  fi

  # 避免过快请求
  sleep 0.5
done

echo ""
echo "下载完成！"
echo "文件位置: $TAROT_CARDS_DIR/"
ls -la "$TAROT_CARDS_DIR/" | head -30