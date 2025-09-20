import boto3
import json
import uuid
import os

s3 = boto3.client("s3")
polly = boto3.client("polly")

def lambda_handler(event, context):
    try:
        # Parse request body
        body = json.loads(event.get("body", "{}"))
        text = body.get("text", "").strip()
        voice_id = body.get("voice_id", "Joanna")
        output_format = body.get("output_format", "mp3")

        if not text:
            return _response(400, {"error": "No text provided."})

        # Call Polly to synthesize speech
        polly_response = polly.synthesize_speech(
            Text=text,
            OutputFormat=output_format,
            VoiceId=voice_id
        )

        # Generate unique file name
        audio_id = str(uuid.uuid4())
        filename = f"{audio_id}.{output_format}"
        bucket = os.environ["AUDIO_BUCKET"]

        # Upload audio file to S3
        s3.put_object(
            Bucket=bucket,
            Key=filename,
            Body=polly_response["AudioStream"].read(),
            ContentType="audio/mpeg"
        )

        # Generate a pre-signed URL (valid for 1 hour)
        presigned_url = s3.generate_presigned_url(
            "get_object",
            Params={"Bucket": bucket, "Key": filename},
            ExpiresIn=3600
        )

        return _response(200, {
            "download_url": presigned_url,
            "audio_id": audio_id,
            "format": output_format
        })

    except Exception as e:
        print("Error:", str(e))
        return _response(500, {"error": str(e)})

# Helper to format responses with CORS headers
def _response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Methods": "OPTIONS,POST",
            "Access-Control-Allow-Headers": "Content-Type"
        },
        "body": json.dumps(body)
    }
