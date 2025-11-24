#!/bin/bash

# AWS メール通知検証用CDKデプロイスクリプト

set -e

# 色付き出力用
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}AWS メール通知検証用CDKデプロイ${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# プロファイル設定（デフォルト値、環境変数で上書き可能）
PROFILE="${AWS_PROFILE:-default}"
REGION="${AWS_REGION:-ap-northeast-1}"

echo -e "${YELLOW}使用するプロファイル: ${PROFILE}${NC}"
echo -e "${YELLOW}リージョン: ${REGION}${NC}"
echo ""

# メールアドレスの確認
if [ -z "$TEST_EMAIL" ]; then
  echo -e "${RED}エラー: TEST_EMAIL環境変数が設定されていません${NC}"
  echo ""
  echo "以下のコマンドで設定してください:"
  echo "  export TEST_EMAIL=your@email.com"
  echo ""
  exit 1
fi

echo -e "${GREEN}テスト用メールアドレス: ${TEST_EMAIL}${NC}"
echo ""

# AWS認証情報の確認
echo -e "${YELLOW}AWS認証情報を確認中...${NC}"
aws sts get-caller-identity --profile $PROFILE > /dev/null 2>&1
if [ $? -ne 0 ]; then
  echo -e "${RED}エラー: AWSプロファイル '${PROFILE}' にアクセスできません${NC}"
  exit 1
fi

ACCOUNT_ID=$(aws sts get-caller-identity --profile $PROFILE --query Account --output text)
echo -e "${GREEN}✓ AWSアカウント: ${ACCOUNT_ID}${NC}"
echo ""

# 依存関係のインストール
echo -e "${YELLOW}依存関係をインストール中...${NC}"
npm install
echo -e "${GREEN}✓ 完了${NC}"
echo ""

# ビルド
echo -e "${YELLOW}TypeScriptをビルド中...${NC}"
npm run build
echo -e "${GREEN}✓ 完了${NC}"
echo ""

# CDK Bootstrap確認
echo -e "${YELLOW}CDK Bootstrapを確認中...${NC}"
echo "初回の場合は以下のコマンドを実行してください:"
echo "  cdk bootstrap --profile ${PROFILE}"
echo ""

# デプロイ前の差分確認
echo -e "${YELLOW}デプロイ前の差分を確認中...${NC}"
cdk diff --profile $PROFILE -c testEmail=$TEST_EMAIL
echo ""

# デプロイ確認
read -p "デプロイを実行しますか？ (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo -e "${YELLOW}デプロイをキャンセルしました${NC}"
  exit 0
fi

# デプロイ実行
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}デプロイを開始します...${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

cdk deploy \
  --profile $PROFILE \
  -c testEmail=$TEST_EMAIL \
  --require-approval never

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}デプロイが完了しました！${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

echo -e "${YELLOW}次のステップ:${NC}"
echo ""
echo "1. メールボックスを確認してください"
echo "   - SNSサブスクリプション確認メール → 確認リンクをクリック"
echo "   - SESメールアドレス検証メール → 検証リンクをクリック"
echo ""
echo "2. 確認後、Lambda関数を実行してメール送信テストを行います"
echo ""
echo "   SNS送信テスト:"
echo "   aws lambda invoke --function-name AwsMailTestStack-SnsTestFunction \\"
echo "     --profile ${PROFILE} --region ${REGION} response-sns.json"
echo ""
echo "   SES送信テスト:"
echo "   aws lambda invoke --function-name AwsMailTestStack-SesTestFunction \\"
echo "     --profile ${PROFILE} --region ${REGION} response-ses.json"
echo ""
echo "3. 受信したメールを比較してスクリーンショットを取得"
echo ""
echo -e "${YELLOW}クリーンアップ:${NC}"
echo "  cdk destroy --profile ${PROFILE}"
echo ""

