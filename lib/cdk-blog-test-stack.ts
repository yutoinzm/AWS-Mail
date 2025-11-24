import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as sns from 'aws-cdk-lib/aws-sns';
import * as subscriptions from 'aws-cdk-lib/aws-sns-subscriptions';
import * as ses from 'aws-cdk-lib/aws-ses';
import * as lambda from 'aws-cdk-lib/aws-lambda';
import * as iam from 'aws-cdk-lib/aws-iam';
import * as path from 'path';

export interface MailTestStackProps extends cdk.StackProps {
  // 検証用メールアドレスを外部から指定
  testEmailAddress: string;
}

export class CdkBlogTestStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props: MailTestStackProps) {
    super(scope, id, props);

    // =========================================
    // 1. SNS トピック
    // =========================================
    const topic = new sns.Topic(this, 'MailTestTopic', {
      displayName: 'AWS メール通知検証用SNSトピック',
      topicName: 'aws-mail-test-sns-topic',
    });

    // メールサブスクリプション（手動で確認が必要）
    topic.addSubscription(
      new subscriptions.EmailSubscription(props.testEmailAddress)
    );

    // =========================================
    // 2. SES メールアドレス検証
    // =========================================
    const emailIdentity = new ses.EmailIdentity(this, 'MailTestEmailIdentity', {
      identity: ses.Identity.email(props.testEmailAddress),
    });

    // =========================================
    // 3. Lambda関数: SNS送信テスト
    // =========================================
    const snsTestFunction = new lambda.Function(this, 'SnsTestFunction', {
      runtime: lambda.Runtime.PYTHON_3_12,
      handler: 'index.handler',
      code: lambda.Code.fromAsset(path.join(__dirname, '../lambda/sns-test')),
      environment: {
        TOPIC_ARN: topic.topicArn,
      },
      timeout: cdk.Duration.seconds(30),
    });

    // SNSへの権限付与
    topic.grantPublish(snsTestFunction);

    // =========================================
    // 4. Lambda関数: SES送信テスト
    // =========================================
    const sesTestFunction = new lambda.Function(this, 'SesTestFunction', {
      runtime: lambda.Runtime.PYTHON_3_12,
      handler: 'index.handler',
      code: lambda.Code.fromAsset(path.join(__dirname, '../lambda/ses-test')),
      environment: {
        FROM_EMAIL: props.testEmailAddress,
        TO_EMAIL: props.testEmailAddress,
      },
      timeout: cdk.Duration.seconds(30),
    });

    // SESへの権限付与
    sesTestFunction.addToRolePolicy(
      new iam.PolicyStatement({
        effect: iam.Effect.ALLOW,
        actions: ['ses:SendEmail', 'ses:SendRawEmail'],
        resources: ['*'],
      })
    );

    // =========================================
    // 出力
    // =========================================
    new cdk.CfnOutput(this, 'SnsTopicArn', {
      value: topic.topicArn,
      description: 'SNSトピックのARN',
    });

    new cdk.CfnOutput(this, 'SnsTestFunctionName', {
      value: snsTestFunction.functionName,
      description: 'SNS送信テスト用Lambda関数名',
    });

    new cdk.CfnOutput(this, 'SesTestFunctionName', {
      value: sesTestFunction.functionName,
      description: 'SES送信テスト用Lambda関数名',
    });

    new cdk.CfnOutput(this, 'TestEmailAddress', {
      value: props.testEmailAddress,
      description: '検証用メールアドレス',
    });
  }
}
