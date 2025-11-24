import json
import os
import boto3
from datetime import datetime

ses = boto3.client('ses')

def handler(event, context):
    """
    SESメール送信のテスト用Lambda関数
    """
    from_email = os.environ['FROM_EMAIL']
    to_email = os.environ['TO_EMAIL']
    
    # テストメッセージの作成
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    subject = f'【SESテスト】メール通知検証 - {timestamp}'
    
    # HTMLメール本文
    html_body = f"""
    <html>
    <head>
        <style>
            body {{
                font-family: Arial, 'Hiragino Sans', 'Hiragino Kaku Gothic ProN', Meiryo, sans-serif;
                line-height: 1.6;
                color: #333;
            }}
            .header {{
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                padding: 30px;
                text-align: center;
            }}
            .content {{
                padding: 30px;
                background-color: #f9f9f9;
            }}
            .info-box {{
                background-color: white;
                border-left: 4px solid #667eea;
                padding: 15px;
                margin: 20px 0;
            }}
            .checklist {{
                background-color: white;
                padding: 20px;
                border-radius: 5px;
            }}
            .checklist li {{
                margin: 10px 0;
            }}
            .footer {{
                text-align: center;
                padding: 20px;
                color: #666;
                font-size: 12px;
            }}
        </style>
    </head>
    <body>
        <div class="header">
            <h1>🎯 SES メール送信テスト</h1>
            <p>AWS メール通知検証用</p>
        </div>
        <div class="content">
            <p>これはAmazon SES経由のHTMLメール送信テストです。</p>
            
            <div class="info-box">
                <h3>📊 送信情報</h3>
                <p><strong>送信時刻:</strong> {timestamp}</p>
                <p><strong>Lambda関数:</strong> {context.function_name}</p>
                <p><strong>リクエストID:</strong> {context.aws_request_id}</p>
            </div>
            
            <div class="checklist">
                <h3>✅ 検証ポイント</h3>
                <ul>
                    <li>✓ 送信元アドレスのカスタマイズ</li>
                    <li>✓ HTMLメールのレンダリング</li>
                    <li>✓ CSSスタイリング</li>
                    <li>✓ 絵文字の表示</li>
                    <li>✓ 日本語の表示</li>
                </ul>
            </div>
            
            <p><strong>SNSとの違い:</strong></p>
            <ul>
                <li>HTMLで装飾されたメール</li>
                <li>送信元アドレスをカスタマイズ可能</li>
                <li>プロフェッショナルな見た目</li>
            </ul>
        </div>
        <div class="footer">
            <p>このメールはAmazon SES経由で送信されています</p>
            <p>AWS SNS vs SES メール通知検証用</p>
        </div>
    </body>
    </html>
    """
    
    # テキスト版（HTMLメール非対応の場合の代替）
    text_body = f"""
これはSES経由のメール送信テストです。

送信時刻: {timestamp}
Lambda関数: {context.function_name}
リクエストID: {context.aws_request_id}

【検証ポイント】
✓ 送信元アドレスのカスタマイズ
✓ HTMLメールのレンダリング
✓ CSSスタイリング
✓ 絵文字の表示
✓ 日本語の表示

SNSとの違い:
- HTMLで装飾されたメール
- 送信元アドレスをカスタマイズ可能
- プロフェッショナルな見た目

このメールはAmazon SES経由で送信されています。
    """
    
    try:
        # SESでメール送信
        response = ses.send_email(
            Source=from_email,
            Destination={
                'ToAddresses': [to_email]
            },
            Message={
                'Subject': {
                    'Data': subject,
                    'Charset': 'UTF-8'
                },
                'Body': {
                    'Html': {
                        'Data': html_body,
                        'Charset': 'UTF-8'
                    },
                    'Text': {
                        'Data': text_body,
                        'Charset': 'UTF-8'
                    }
                }
            }
        )
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'SESメール送信成功',
                'messageId': response['MessageId'],
                'timestamp': timestamp
            }, ensure_ascii=False)
        }
        
    except Exception as e:
        print(f'エラー: {str(e)}')
        return {
            'statusCode': 500,
            'body': json.dumps({
                'message': 'SESメール送信失敗',
                'error': str(e)
            }, ensure_ascii=False)
        }

