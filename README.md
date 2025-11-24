# AWS メール通知検証 CDK プロジェクト

AWS SNS と SES のメール送信機能を検証するための環境

## 📦 構成内容

- **SNS トピック**: メール通知用
- **SES メールアドレス検証**: 送信元・送信先
- **Lambda関数 × 2**: SNS/SES送信テスト用
- **IAMロール**: 必要な権限設定

## 🚀 セットアップ手順

### 1. 前提条件

- Node.js & npm がインストール済み
- AWS CLI がインストール済み
- AWSプロファイルが設定済み

### 2. 依存関係のインストール

```bash
cd cdk-blog-test
npm install
```

### 3. AWS認証情報の設定

AWSプロファイルを使用する場合:

```bash
export AWS_PROFILE=your-profile
export AWS_REGION=ap-northeast-1
```

デフォルトの認証情報を使用する場合は省略可能です。

### 4. テスト用メールアドレスの設定

```bash
export TEST_EMAIL=your@email.com
```

または、デプロイ時に指定:

```bash
cdk deploy -c testEmail=your@email.com
```

### 5. CDK Bootstrap（初回のみ）

```bash
cdk bootstrap
```

プロファイルを使用する場合:

```bash
cdk bootstrap --profile your-profile
```

### 6. デプロイ

```bash
# ビルド
npm run build

# 差分確認
cdk diff

# デプロイ
cdk deploy
```

プロファイルを使用する場合は `--profile your-profile` を追加してください。

## 📧 メール送信テスト方法

### SNSサブスクリプションの確認

デプロイ後、指定したメールアドレスに **サブスクリプション確認メール** が届きます。
メール内の確認リンクをクリックしてください。

### SESメールアドレスの検証

デプロイ後、指定したメールアドレスに **検証メール** が届きます。
メール内の検証リンクをクリックしてください。

### Lambda関数の実行

#### 方法1: AWS CLI

```bash
# SNS送信テスト
aws lambda invoke \
  --function-name AwsMailTestStack-SnsTestFunction \
  --region ap-northeast-1 \
  response-sns.json

# SES送信テスト
aws lambda invoke \
  --function-name AwsMailTestStack-SesTestFunction \
  --region ap-northeast-1 \
  response-ses.json
```

プロファイルを使用する場合は `--profile your-profile` を追加してください。

#### 方法2: Management Console

1. Lambda コンソールを開く
2. 関数を選択
3. 「テスト」タブで実行

### 受信メールの確認

- SNS: プレーンテキストメール
- SES: HTMLメール（装飾あり）

両方を比較してスクリーンショットを取得！

## 📊 コスト見積もり

- SNS: $0（月1,000通まで無料）
- SES: $0（テスト程度）
- Lambda: $0（無料枠内）
- **合計: ほぼ無料**

## 🗑️ クリーンアップ

検証終了後、リソースを削除:

```bash
cdk destroy
```

プロファイルを使用する場合:

```bash
cdk destroy --profile your-profile
```

## 📝 検証チェックリスト

### SNS
- [ ] サブスクリプション確認メールを受信
- [ ] 確認リンクをクリック
- [ ] Lambda関数を実行
- [ ] メールを受信
- [ ] 送信元アドレスを確認（no-reply@sns.amazonaws.com）
- [ ] メールの見た目をスクリーンショット
- [ ] HTMLメールの送信を試行（失敗することを確認）

### SES
- [ ] メールアドレス検証メールを受信
- [ ] 検証リンクをクリック
- [ ] Lambda関数を実行
- [ ] メールを受信
- [ ] 送信元アドレスを確認（指定したアドレス）
- [ ] HTMLメールのレンダリングを確認
- [ ] メールの見た目をスクリーンショット

### 比較
- [ ] SNSとSESのメールを並べて比較
- [ ] 見た目の違いを記録
- [ ] 送信元の違いを記録
- [ ] セットアップの手間を記録

## 🎯 出力されるARN

デプロイ成功後、以下の情報が出力されます:

- `SnsTopicArn`: SNSトピックのARN
- `SnsTestFunctionName`: SNS送信テスト用Lambda関数名
- `SesTestFunctionName`: SES送信テスト用Lambda関数名
- `TestEmailAddress`: 検証用メールアドレス

## ⚠️ 注意事項

1. **SESはサンドボックスモード**
   - 検証済みアドレスにのみ送信可能
   - 本番環境への移行は申請が必要

2. **SNSサブスクリプション確認が必須**
   - 確認しないとメールが届かない

3. **コスト監視**
   - AWS Budgetsでアラート設定推奨

4. **個人情報の保護**
   - スクリーンショットから個人情報を除去
   - アカウントIDをマスク

## 🔗 関連ドキュメント

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [Amazon SNS Documentation](https://docs.aws.amazon.com/sns/)
- [Amazon SES Documentation](https://docs.aws.amazon.com/ses/)
