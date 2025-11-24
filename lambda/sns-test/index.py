import json
import os
import boto3
from datetime import datetime

sns = boto3.client('sns')

def handler(event, context):
    """
    SNSメール送信のテスト用Lambda関数
    """
    topic_arn = os.environ['TOPIC_ARN']
    
    # テストメッセージの作成
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    subject = f'【SNSテスト】メール通知検証 - {timestamp}'
    message = f"""
これはSNS経由のメール送信テストです。

送信時刻: {timestamp}
Lambda関数: {context.function_name}
リクエストID: {context.aws_request_id}

【検証ポイント】
✓ 送信元アドレスの確認
✓ メールのフォーマット（プレーンテキスト）
✓ 件名の表示
✓ 配信解除リンクの位置

このメールはAWS SNS経由で送信されています。
    """
    
    try:
        # SNSにメッセージを公開
        response = sns.publish(
            TopicArn=topic_arn,
            Message=message,
            Subject=subject
        )
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'SNSメール送信成功',
                'messageId': response['MessageId'],
                'timestamp': timestamp
            }, ensure_ascii=False)
        }
        
    except Exception as e:
        print(f'エラー: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({
                'message': 'SNSメール送信失敗',
                'error': str(e)
            }, ensure_ascii=False)
        }

