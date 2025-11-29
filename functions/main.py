# functions/main.py
import json, os, base64, tempfile
import requests
from firebase_functions import https_fn, options
from firebase_admin import initialize_app
import subprocess, shlex
from twilio.rest import Client

# Initialize Firebase Admin (only once)
try:
    initialize_app()
except ValueError:
    pass  # Already initialized

TEXT_API_URL  = "https://brave-haven-ai-1001168856447.us-central1.run.app/analyze/text"
AUDIO_API_URL = "https://brave-haven-ai-1001168856447.us-central1.run.app/analyze/voice"
TIMEOUT_SEC   = 240

# Twilio Configuration
TWILIO_ACCOUNT_SID = os.environ.get('TWILIO_ACCOUNT_SID', '')
TWILIO_AUTH_TOKEN = os.environ.get('TWILIO_AUTH_TOKEN', '')
TWILIO_PHONE_NUMBER = os.environ.get('TWILIO_PHONE_NUMBER', '')
TWILIO_WHATSAPP_NUMBER = os.environ.get('TWILIO_WHATSAPP_NUMBER', 'whatsapp:+14155238886')

def _best_text(payload: dict | str):
    """Extract the best text response from API payload"""
    if isinstance(payload, str):
        return payload.strip()
    if isinstance(payload, dict):
        for k in ("response", "reply", "answer", "message", "text"):
            v = payload.get(k)
            if isinstance(v, str):
                return v.strip()
    return payload


@https_fn.on_call(
    cors=options.CorsOptions(
        cors_origins="*",
        cors_methods=["POST"]
    )
)
def analyzetext(req: https_fn.CallableRequest) -> dict:
    """Analyze text input using AI API - Callable function"""

    data = req.data or {}
    text = (data.get("text") or "").strip()
    custom_red_flags = data.get("custom_red_flags", [])
    custom_green_flags = data.get("custom_green_flags", [])

    if not text:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Missing 'text'"
        )

    # Get user_id if authenticated, otherwise use anonymous
    user_id = req.auth.uid if req.auth else "anonymous"

    try:
        r = requests.post(
            TEXT_API_URL,
            headers={"Content-Type": "application/json"},
            json={
                "text": text,
                "user_id": user_id,
                "custom_red_flags": custom_red_flags,
                "custom_green_flags": custom_green_flags
            },
            timeout=TIMEOUT_SEC,
        )
        r.raise_for_status()
        out = _best_text(r.json())

        return {"result": out}

    except requests.RequestException as e:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.UNAVAILABLE,
            message=f"AI text API unreachable: {e}"
        )
    except json.JSONDecodeError:
        out = r.text.strip()
        return {"result": out}


@https_fn.on_call(
    cors=options.CorsOptions(
        cors_origins="*",
        cors_methods=["POST"]
    )
)
def analyzeaudio(req: https_fn.CallableRequest) -> dict:
    """Analyze audio input using AI API - Callable function"""

    data = req.data or {}
    b64 = data.get("fileBase64")
    custom_red_flags = data.get("custom_red_flags", [])
    custom_green_flags = data.get("custom_green_flags", [])

    if not b64:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Missing 'fileBase64'"
        )

    try:
        audio_bytes = base64.b64decode(b64)
    except Exception:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message="Invalid base64 in 'fileBase64'"
        )

    if len(audio_bytes) < 1000:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
            message=f"Audio file too small: {len(audio_bytes)} bytes"
        )

    user_id = req.auth.uid if req.auth else "anonymous"

    src_path = None
    wav_path = None
    file_handle = None

    try:
        with tempfile.NamedTemporaryFile(delete=False, suffix=".m4a") as src:
            src.write(audio_bytes)
            src_path = src.name

        with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as w:
            wav_path = w.name

        cmd = (
            f"ffmpeg -y -i {shlex.quote(src_path)} "
            f"-ac 1 -ar 16000 -c:a pcm_s16le {shlex.quote(wav_path)}"
        )

        subprocess.run(
            cmd, shell=True, check=True,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE
        )

        file_handle = open(wav_path, "rb")
        files = {"file": ("audio.wav", file_handle, "audio/wav")}
        form_data = {
            "user_id": user_id,
            "custom_red_flags": json.dumps(custom_red_flags),
            "custom_green_flags": json.dumps(custom_green_flags)
        }

        resp = requests.post(AUDIO_API_URL, files=files, data=form_data, timeout=TIMEOUT_SEC)

        if resp.status_code >= 400:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INTERNAL,
                message=f"AI AUDIO API error {resp.status_code}: {resp.text[:300]}"
            )

        try:
            out = _best_text(resp.json())
        except json.JSONDecodeError:
            out = resp.text.strip()

        return {"result": out}

    except subprocess.CalledProcessError as e:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Audio conversion failed: {e.stderr.decode(errors='ignore')[:400]}"
        )
    except requests.RequestException as e:
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.UNAVAILABLE,
            message=f"AI AUDIO API unreachable: {e}"
        )
    finally:
        if file_handle:
            file_handle.close()
        for p in (src_path, wav_path):
            if p and os.path.exists(p):
                try:
                    os.remove(p)
                except Exception:
                    pass


# ============================================================================
# SIMPLIFIED SOS FUNCTION - Just Send Pre-formatted Messages
# ============================================================================

@https_fn.on_call(
    cors=options.CorsOptions(cors_origins="*", cors_methods=["POST"])
)
def sendSosAlert(req: https_fn.CallableRequest) -> dict:
    try:
        if not TWILIO_ACCOUNT_SID or not TWILIO_AUTH_TOKEN:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.FAILED_PRECONDITION,
                message="Twilio credentials not configured"
            )

        data = req.data or {}
        messages = data.get("messages", [])

        if not messages:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="No messages provided"
            )

        # Init Twilio
        try:
            twilio_client = Client(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
        except Exception as e:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INTERNAL,
                message=f"Twilio client init failed: {str(e)}"
            )

        results = []
        for msg in messages:
            recipient_id   = msg.get('recipientId', '')
            recipient_name = msg.get('recipientName', '')
            phone          = msg.get('phone', '')
            contact_type   = msg.get('contactType', 'sms')
            message_body   = msg.get('message', '')

            if not phone or not message_body:
                results.append({
                    'recipientId': recipient_id,
                    'recipientName': recipient_name,
                    'phone': phone,
                    'sms': {'success': False, 'error': 'Missing phone or message'},
                    'whatsapp': None
                })
                continue

            result = {'recipientId': recipient_id, 'recipientName': recipient_name,
                      'phone': phone, 'sms': None, 'whatsapp': None}

            # SMS
            if contact_type in ['sms', 'both']:
                try:
                    sms = twilio_client.messages.create(
                        body=message_body, from_=TWILIO_PHONE_NUMBER, to=phone
                    )
                    result['sms'] = {'success': True, 'sid': sms.sid, 'status': sms.status}
                except Exception as e:
                    # Don’t crash the callable — report per-recipient failure
                    code = getattr(e, 'code', None)
                    result['sms'] = {'success': False, 'error': str(e), 'code': code}

            # WhatsApp
            if contact_type in ['whatsapp', 'both']:
                try:
                    to_wa = f"whatsapp:{phone}" if not phone.startswith('whatsapp:') else phone
                    wa = twilio_client.messages.create(
                        body=message_body, from_=TWILIO_WHATSAPP_NUMBER, to=to_wa
                    )
                    result['whatsapp'] = {'success': True, 'sid': wa.sid, 'status': wa.status}
                except Exception as e:
                    code = getattr(e, 'code', None)
                    result['whatsapp'] = {'success': False, 'error': str(e), 'code': code}

            results.append(result)

        total_sent = sum(
            1 for r in results
            if (r.get('sms', {}) or {}).get('success') or
               (r.get('whatsapp', {}) or {}).get('success')
        )

        return {'success': True, 'results': results,
                'totalSent': total_sent, 'totalFailed': len(messages) - total_sent}

    except https_fn.HttpsError:
        # Re-raise known, typed errors
        raise
    except Exception as e:
        import traceback
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Unhandled error: {e}",
            details={'trace': traceback.format_exc()[:4000]}
        )



@https_fn.on_call(
    cors=options.CorsOptions(
        cors_origins="*",
        cors_methods=["POST"]
    )
)
def testTwilioConfig(req: https_fn.CallableRequest) -> dict:
    """Test Twilio configuration"""

    if not TWILIO_ACCOUNT_SID or not TWILIO_AUTH_TOKEN:
        return {
            'success': False,
            'error': 'Twilio credentials not configured'
        }

    try:
        client = Client(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
        account = client.api.accounts(TWILIO_ACCOUNT_SID).fetch()

        return {
            'success': True,
            'accountSid': account.sid,
            'accountStatus': account.status,
            'phoneNumber': TWILIO_PHONE_NUMBER,
            'whatsappNumber': TWILIO_WHATSAPP_NUMBER
        }
    except Exception as e:
        return {
            'success': False,
            'error': str(e)
        }