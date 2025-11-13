import json
import time
import os

def lambda_handler(event, context):
    # 1. Log the incoming request (Useful for debugging)
    print("Received event: " + json.dumps(event, indent=2))

    # 2. Simulate "Heavy Work" (e.g., processing an image)
    # This delay helps us test Concurrency limits later.
    print("Starting processing task...")
    time.sleep(2) 
    print("Processing task complete.")

    # 3. Return a success response
    return {
        'statusCode': 200,
        'body': json.dumps('Task processed successfully!'),
        'headers': {
            'Content-Type': 'application/json'
        }
    }
