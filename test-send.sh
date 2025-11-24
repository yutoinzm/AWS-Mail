#!/bin/bash

# メール送信テスト用スクリプト

set -e

# 色付き出力用
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# プロファイル設定（環境変数で上書き可能）
PROFILE="${AWS_PROFILE:-default}"
REGION="${AWS_REGION:-ap-northeast-1}"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}メール送信テスト${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# 送信タイプの選択
echo "送信テストを選択してください:"
echo "  1) SNS送信テスト"
echo "  2) SES送信テスト"
echo "  3) 両方実行"
echo ""
read -p "選択 (1-3): " -n 1 -r
echo
echo ""

case $REPLY in
  1)
    TEST_TYPE="sns"
    ;;
  2)
    TEST_TYPE="ses"
    ;;
  3)
    TEST_TYPE="both"
    ;;
  *)
    echo -e "${RED}無効な選択です${NC}"
    exit 1
    ;;
esac

# SNS送信テスト
if [ "$TEST_TYPE" = "sns" ] || [ "$TEST_TYPE" = "both" ]; then
  echo -e "${BLUE}========================================${NC}"
  echo -e "${BLUE}SNS送信テストを実行中...${NC}"
  echo -e "${BLUE}========================================${NC}"
  echo ""
  
  aws lambda invoke \
    --function-name AwsMailTestStack-SnsTestFunction \
    --profile $PROFILE \
    --region $REGION \
    response-sns.json
  
  echo ""
  echo -e "${GREEN}✓ SNS送信テスト完了${NC}"
  echo ""
  cat response-sns.json | python3 -m json.tool
  echo ""
  echo -e "${YELLOW}【確認ポイント】${NC}"
  echo "  □ メールボックスを確認"
  echo "  □ 送信元アドレス: no-reply@sns.amazonaws.com"
  echo "  □ プレーンテキスト形式"
  echo "  □ 配信解除リンクの位置"
  echo "  □ スクリーンショット取得"
  echo ""
fi

# SES送信テスト
if [ "$TEST_TYPE" = "ses" ] || [ "$TEST_TYPE" = "both" ]; then
  echo -e "${BLUE}========================================${NC}"
  echo -e "${BLUE}SES送信テストを実行中...${NC}"
  echo -e "${BLUE}========================================${NC}"
  echo ""
  
  aws lambda invoke \
    --function-name AwsMailTestStack-SesTestFunction \
    --profile $PROFILE \
    --region $REGION \
    response-ses.json
  
  echo ""
  echo -e "${GREEN}✓ SES送信テスト完了${NC}"
  echo ""
  cat response-ses.json | python3 -m json.tool
  echo ""
  echo -e "${YELLOW}【確認ポイント】${NC}"
  echo "  □ メールボックスを確認"
  echo "  □ 送信元アドレス: 指定したアドレス"
  echo "  □ HTMLメール形式"
  echo "  □ CSSスタイリング"
  echo "  □ スクリーンショット取得"
  echo ""
fi

# 比較ポイントの表示
if [ "$TEST_TYPE" = "both" ]; then
  echo -e "${GREEN}========================================${NC}"
  echo -e "${GREEN}比較検証ポイント${NC}"
  echo -e "${GREEN}========================================${NC}"
  echo ""
  echo "□ 両方のメールを並べてスクリーンショット"
  echo "□ 見た目の違いを記録"
  echo "□ 送信元アドレスの違いを確認"
  echo "□ カスタマイズ性の違いを体感"
  echo "□ どちらがプロフェッショナルか評価"
  echo ""
fi

echo -e "${YELLOW}次のステップ:${NC}"
echo "1. メールボックスで受信を確認"
echo "2. スクリーンショットを撮影"
echo "3. 比較メモを記録"
echo "4. 記事の下書きに反映"
echo ""

