#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { CdkBlogTestStack } from '../lib/cdk-blog-test-stack';

const app = new cdk.App();

// 検証用メールアドレスを環境変数またはコンテキストから取得
const testEmail = app.node.tryGetContext('testEmail') || process.env.TEST_EMAIL;

if (!testEmail) {
  throw new Error(
    'テスト用メールアドレスが指定されていません。\n' +
    '以下のいずれかの方法で指定してください:\n' +
    '1. 環境変数: export TEST_EMAIL=your@email.com\n' +
    '2. コンテキスト: cdk deploy -c testEmail=your@email.com'
  );
}

new CdkBlogTestStack(app, 'AwsMailTestStack', {
  testEmailAddress: testEmail,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'ap-northeast-1',
  },
  description: 'AWS SNS/SES メール通知検証用スタック',
});
