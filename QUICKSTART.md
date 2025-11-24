# 🚀 クイックスタート

AWS メール通知検証用CDK環境を5分でセットアップ！

## 📋 前提条件

```bash
# Node.js & npm
node --version
npm --version

# AWS CLI
aws --version

# プロファイル設定確認
aws sts get-caller-identity --profile your-profile
```

## ⚡ 最速セットアップ（3ステップ）

### 1. 環境変数を設定

```bash
export AWS_PROFILE=your-profile
export AWS_REGION=ap-northeast-1
export TEST_EMAIL=your@email.com
```

### 2. デプロイスクリプトを実行

```bash
cd cdk-blog-test
./deploy.sh
```

### 3. メール確認 → テスト実行

```bash
# メールボックスで確認メールをクリック（SNS & SES）

# テスト実行
./test-send.sh
```

完了！メールボックスを確認してスクリーンショットを取得 📸

---

## 📝 詳細な手順

### ステップ1: CDK Bootstrap（初回のみ）

```bash
cd cdk-blog-test
npm install
cdk bootstrap --profile your-profile
```

### ステップ2: デプロイ

```bash
export TEST_EMAIL=your@email.com
npm run build
cdk deploy --profile your-profile -c testEmail=$TEST_EMAIL
```

### ステップ3: メールアドレス確認

デプロイ後、2通のメールが届きます:

1. **SNSサブスクリプション確認** → リンクをクリック
2. **SESメールアドレス検証** → リンクをクリック

### ステップ4: テスト実行

#### 方法A: スクリプト使用（推奨）

```bash
./test-send.sh
# 対話式で選択: 1=SNS, 2=SES, 3=両方
```

#### 方法B: AWS CLI直接実行

```bash
# SNS
aws lambda invoke \
  --function-name AwsMailTestStack-SnsTestFunction \
  --profile your-profile \
  response-sns.json

# SES
aws lambda invoke \
  --function-name AwsMailTestStack-SesTestFunction \
  --profile your-profile \
  response-ses.json
```

### ステップ5: 検証

メールボックスで以下を確認:

**SNSメール:**
- ✓ 送信元: `no-reply@sns.amazonaws.com`
- ✓ プレーンテキスト
- ✓ シンプルな見た目

**SESメール:**
- ✓ 送信元: 指定したアドレス
- ✓ HTMLメール（カラフル）
- ✓ プロフェッショナルな見た目

📸 **スクリーンショットを撮影！**

---

## 🎯 検証チェックリスト

```bash
# SNS
□ サブスクリプション確認メール受信
□ 確認リンククリック
□ Lambda実行
□ メール受信
□ スクリーンショット取得

# SES
□ 検証メール受信
□ 検証リンククリック
□ Lambda実行
□ メール受信（HTML）
□ スクリーンショット取得

# 比較
□ 並べて比較
□ 違いをメモ
```

---

## 🗑️ クリーンアップ

```bash
cdk destroy --profile your-profile
```

---

## ⚠️ トラブルシューティング

### メールが届かない

**SNS:**
- サブスクリプション確認をクリックしましたか？
- ステータスが "Confirmed" になっていますか？

**SES:**
- メールアドレス検証をクリックしましたか？
- サンドボックスモードの制限を確認

### Lambda実行エラー

```bash
# ログ確認
aws logs tail /aws/lambda/AwsMailTestStack-SnsTestFunction --follow --profile your-profile
aws logs tail /aws/lambda/AwsMailTestStack-SesTestFunction --follow --profile your-profile
```

### デプロイエラー

```bash
# 差分確認
cdk diff --profile your-profile

# 強制的に再デプロイ
cdk deploy --force --profile your-profile
```

---

## 💡 Tips

### 複数回テスト

Lambda関数は何度でも実行できます:

```bash
# 5回連続で実行
for i in {1..5}; do
  aws lambda invoke --function-name AwsMailTestStack-SnsTestFunction \
    --profile your-profile response-sns-$i.json
  sleep 2
done
```

### HTMLメールをカスタマイズ

`lambda/ses-test/index.py` を編集してデプロイ:

```bash
npm run build
cdk deploy --profile your-profile
```

### CloudWatchでモニタリング

```bash
# メトリクス確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/SNS \
  --metric-name NumberOfMessagesPublished \
  --dimensions Name=TopicName,Value=blog-test-sns-topic \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-12-31T23:59:59Z \
  --period 3600 \
  --statistics Sum \
  --profile your-profile
```

---

## 📚 次のステップ

1. ✅ 両方のメールを受信
2. ✅ スクリーンショットを取得
3. ✅ 違いをメモ
4. 📝 記事の下書きに反映
5. 📊 コスト情報を記録
6. 🎨 比較表を完成させる

---

**Good Luck! 🎉**

