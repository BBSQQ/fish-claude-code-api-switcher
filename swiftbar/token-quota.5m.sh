#!/bin/bash

# <bitbar.title>Token Quota Monitor</bitbar.title>
# <bitbar.version>v1.0</bitbar.version>
# <bitbar.author>Your Name</bitbar.author>
# <bitbar.desc>Monitors API token quota from code-cli.cn</bitbar.desc>
# <bitbar.dependencies>curl,jq</bitbar.dependencies>

# API 配置 - 请替换为你自己的 API URL 和 Key
API_URL="https://your-api-provider.com/api/key/query"
API_KEY="your-api-key-here"

# 查询 API
response=$(curl -s "$API_URL" \
  -H 'accept: application/json, text/plain, */*' \
  -H 'content-type: application/json' \
  -H 'origin: https://www.code-cli.cn' \
  -H 'user-agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36' \
  --data-raw "{\"key_value\":\"$API_KEY\"}")

# 解析 JSON（使用 jq 或 Python）
if command -v jq &> /dev/null; then
  # 使用 jq 解析
  quota_remaining=$(echo "$response" | jq -r '.data.quota_remaining // "N/A"')
  quota_total=$(echo "$response" | jq -r '.data.quota_total // "N/A"')
  success=$(echo "$response" | jq -r '.success // false')
else
  # 使用 Python 解析
  result=$(python3 -c "
import json, sys
try:
    data = json.loads('''$response''')
    if data.get('success'):
        print(f\"{data['data']['quota_remaining']}|{data['data']['quota_total']}|true\")
    else:
        print('N/A|N/A|false')
except:
    print('N/A|N/A|false')
" 2>/dev/null)

  IFS='|' read -r quota_remaining quota_total success <<< "$result"
fi

# 计算使用百分比
if [[ "$quota_remaining" != "N/A" && "$quota_total" != "N/A" ]]; then
  # 确保值是整数
  quota_remaining_int=$(printf "%.0f" "$quota_remaining")
  quota_total_int=$(printf "%.0f" "$quota_total")

  percentage=$(awk "BEGIN {printf \"%.1f\", ($quota_remaining_int/$quota_total_int)*100}")
  used=$(awk "BEGIN {printf \"%.0f\", $quota_total_int - $quota_remaining_int}")

  # 根据剩余量设置图标颜色（使用更醒目的颜色）
  if awk "BEGIN {exit !($percentage >= 50)}"; then
    color="#00CC66"  # 亮绿色
  elif awk "BEGIN {exit !($percentage >= 20)}"; then
    color="#FF9500"  # 橙色
  else
    color="#FF3B30"  # 红色
  fi

  # 菜单栏显示（简洁版）
  echo "💰 $percentage% | color=$color"
  echo "---"
  # 下拉菜单详细信息
  echo "Token 余额详情"
  echo "剩余: $quota_remaining_int tokens | color=$color"
  echo "总量: $quota_total_int tokens"
  echo "已用: $used tokens"
  echo "剩余比例: $percentage%"
  echo "---"
  echo "刷新 | refresh=true"
  echo "打开网站 | href=https://www.code-cli.cn/query"
else
  echo "❌ 查询失败"
  echo "---"
  echo "无法获取数据，请检查网络或 API Key"
  echo "刷新 | refresh=true"
fi
