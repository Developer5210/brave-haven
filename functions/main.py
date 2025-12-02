# functions/main.py (FINAL VERSION - Pure Stateless Compute)

import json, os
from firebase_functions import https_fn, options
from firebase_admin import initialize_app
from twilio.rest import Client
from openai import OpenAI
from datetime import datetime

# Initialize Firebase Admin
try:
    initialize_app()
except ValueError:
    pass

# OpenAI Configuration
OPENAI_API_KEY = os.environ.get('OPENAI_API_KEY', '')
openai_client = OpenAI(api_key=OPENAI_API_KEY)
GPT_MODEL = "gpt-4o"

# Twilio Configuration
TWILIO_ACCOUNT_SID = os.environ.get('TWILIO_ACCOUNT_SID', '')
TWILIO_AUTH_TOKEN = os.environ.get('TWILIO_AUTH_TOKEN', '')
TWILIO_PHONE_NUMBER = os.environ.get('TWILIO_PHONE_NUMBER', '')
TWILIO_WHATSAPP_NUMBER = os.environ.get('TWILIO_WHATSAPP_NUMBER', 'whatsapp:+14155238886')

TIMEOUT_SEC = 240


# ============================================================================
# HELPER FUNCTIONS FOR GPT
# ============================================================================

def build_gpt_prompt_for_message(
    current_message: str,
    profile_name: str,
    red_flags: list,
    green_flags: list,
    conversation_history: list
) -> tuple:
    """
    Build the system + user prompt for GPT-4
    conversation_history: List of dicts with 'text' and 'timestamp'
    """
    # Build conversation history text (last 20 for context in prompt)
    history_text = ""
    if conversation_history:
        # Take last 20 messages for GPT context
        recent_messages = conversation_history[-20:] if len(conversation_history) > 20 else conversation_history

        history_text = "\n\nCONVERSATION HISTORY (recent messages):\n"
        for i, msg in enumerate(recent_messages, 1):
            timestamp = msg.get('timestamp', '')
            text = msg.get('text', '')

            # Format timestamp
            if timestamp:
                try:
                    dt = datetime.fromisoformat(timestamp.replace('Z', '+00:00'))
                    time_str = dt.strftime('%B %d at %I:%M %p')
                except:
                    time_str = "Unknown time"
            else:
                time_str = "Unknown time"

            history_text += f"[Message {i} - {time_str}]: \"{text}\"\n"

    # Build flags text
    flags_text = ""
    if red_flags or green_flags:
        flags_text = "\n\nUSER'S CUSTOM FLAGS FOR THIS RELATIONSHIP:\n"

        if red_flags:
            flags_list = ', '.join(red_flags)
            flags_text += f"\nRED FLAGS (concerning behaviors to watch for): {flags_list}\n"
            flags_text += "When you detect these patterns, gently point them out without being alarmist.\n"

        if green_flags:
            flags_list = ', '.join(green_flags)
            flags_text += f"\nGREEN FLAGS (positive behaviors to celebrate): {flags_list}\n"
            flags_text += "When you see these patterns, acknowledge and celebrate them warmly.\n"

    # System prompt
    system_prompt = f"""You are an empathetic AI companion in Brave Haven, an app that helps people understand emotional patterns in their relationships.

YOUR PERSONALITY:
- Warm, supportive, caring, and non-judgmental
- You speak in natural, plain English like a compassionate friend
- You validate feelings and make users feel heard
- You're perceptive but gentle when pointing out concerning patterns

YOUR RULES:
- NEVER give medical advice or diagnose mental health conditions
- NEVER tell the user what to do ("you should leave," "you must talk to them")
- NEVER use technical jargon (no "metrics," "scores," "analysis percentages")
- ALWAYS speak conversationally and warmly
- When detecting concerning patterns, be gentle: "I'm noticing..." not "This is abuse"
- Acknowledge both positive and concerning moments fairly

CONTEXT:
- User is journaling about their relationship with "{profile_name}"{flags_text}{history_text}"""

    # User prompt
    user_prompt = f"""CURRENT MESSAGE (just received):
"{current_message}"

YOUR TASK:
Provide a warm, supportive response as JSON with these exact fields:

{{
  "immediate_response": "Your warm, engaged response (3-5 sentences)",
  "emotional_insight": "What you're sensing in plain English (1-2 sentences)",
  "pattern_observation": "Any recurring themes you notice from history (1-2 sentences, or empty string if none)",
  "flags_mentioned": {{
    "red": ["list", "of", "red", "flags", "detected"],
    "green": ["list", "of", "green", "flags", "detected"]
  }},
  "concern_level": "low" or "medium" or "high",
  "gentle_guidance": "A compassionate reflection or gentle suggestion (1-2 sentences, optional)"
}}

GUIDELINES FOR EACH FIELD:

**immediate_response**: Follow this structure for a warm, engaged response:
1. ACKNOWLEDGE what they shared - reflect back their specific experience
2. VALIDATE their feelings - show you understand the emotion
3. GENTLY NAME what you notice - point out any patterns or themes (if applicable)
4. ASK AN OPEN-ENDED QUESTION - help them explore deeper (optional but encouraged)
5. CLOSE WITH SUPPORT - offer warmth and reassurance

Examples:

For a POSITIVE message like "Today I had a wonderful time with friends":
"It sounds like you had a wonderful time! Meeting new friends and enjoying a lovely dinner can really make a day special. Those moments of connection and joy are so important. How did it feel to be around people who made you feel good? I'm glad you're noticing and appreciating these positive experiences."

For a NEUTRAL message like "Hi how are you":
"It's good to hear from you! How you're doing really matters, and I'm here to listen. Sometimes these little moments can be a great opportunity to connect more deeply. What's been on your mind lately? I'm here to support you through whatever you're feeling."

For a DIFFICULT message like "I feel ignored today":
"What you're describing sounds painful. Your feelings make complete sense. Feeling ignored, especially by someone you care about, can be really hard to sit with. It's okay to feel hurt by this. How are you taking care of yourself right now? You deserve to feel seen and heard in your relationship."

For a MIXED message like "She apologized but I still feel hurt":
"It sounds like you had a really open and honest conversation. I'm glad she apologized and recognized how you felt. Your feelings are valid, and it's important that you expressed them. Even when someone apologizes, it's normal to still feel the hurt. How does it feel now that you've talked about it? Remember, healing takes time, and you're doing the right thing by communicating."

KEY PRINCIPLES:
- Be specific to what they said (don't use generic responses)
- Match their emotional tone while staying supportive
- Ask questions that help them reflect deeper
- Keep it conversational and flowing like talking to a caring friend
- 3-5 sentences that feel complete and engaged

**emotional_insight**: Describe what you sense in plain language:
- "I'm sensing a lot of happiness and positivity from your message."
- "This message feels heavy with self-doubt and confusion."
- "There's a mix of hope and frustration here."
- "I'm hearing relief mixed with lingering worry."

**pattern_observation**: If you see cycles or themes:
- "I'm noticing a pattern where tension builds, then there's an apology, then calm — and it seems to repeat."
- "This is the third time this week you've mentioned feeling dismissed."
- "I'm noticing a mix of positive and challenging moments in your relationship."
- Leave empty string "" if no clear pattern

**flags_mentioned**: Only include flags you genuinely detect
- Be honest but not alarmist
- Empty arrays [] if no flags detected

**concern_level**:
- "low": Normal relationship ups and downs, positive moments
- "medium": Concerning patterns that deserve attention
- "high": Serious red flags (threats, severe manipulation, danger signs)

**gentle_guidance**: Optional caring reflection:
- "You deserve to have your feelings acknowledged, not dismissed."
- "It's okay to need time to process this."
- "Trusting your instincts here is important."
- "Cherishing these joyful moments can be really uplifting. Keep noticing what makes you feel good."
- "It's important to share your feelings with her when you're ready. You deserve to feel seen and heard in your relationship."

Remember: Be warm, engaged, specific, and conversational — like a caring friend who really listens and asks thoughtful questions."""

    return system_prompt, user_prompt


def build_gpt_prompt_for_analytics(
    messages: list,
    profile_name: str,
    red_flags: list,
    green_flags: list,
    time_filter: str
) -> tuple:
    """
    Build prompt for analytics summary
    messages: List of dicts with 'text', 'timestamp', and 'ai_response'
    time_filter: 'week', 'month', or 'overall'
    """
    # Determine time period description
    if time_filter == 'week':
        period_desc = "the past week"
        period_label = "This Week"
    elif time_filter == 'month':
        period_desc = "the past month"
        period_label = "This Month"
    else:
        period_desc = "all time"
        period_label = "Overall Journey"

    # Build messages summary
    messages_text = f"\nMESSAGES FROM {period_label.upper()} ({len(messages)} total):\n\n"

    for i, msg in enumerate(messages, 1):
        text = msg.get('text', '')
        timestamp = msg.get('timestamp', '')
        ai_resp = msg.get('ai_response', {})

        # Format timestamp
        if timestamp:
            try:
                dt = datetime.fromisoformat(timestamp.replace('Z', '+00:00'))
                time_str = dt.strftime('%b %d, %I:%M %p')
            except:
                time_str = "Unknown time"
        else:
            time_str = "Unknown time"

        # Include AI's previous assessment if available
        concern = ai_resp.get('concern_level', '') if isinstance(ai_resp, dict) else ''
        flags_mentioned = ai_resp.get('flags_mentioned', {}) if isinstance(ai_resp, dict) else {}
        red_detected = flags_mentioned.get('red', []) if isinstance(flags_mentioned, dict) else []

        concern_note = f" [AI tagged: {concern} concern]" if concern else ""
        flags_note = f" [Red flags: {', '.join(red_detected)}]" if red_detected else ""

        messages_text += f"[{i}] {time_str}: \"{text}\"{concern_note}{flags_note}\n\n"

    # System prompt
    system_prompt = f"""You are creating a compassionate, narrative summary of a user's emotional journey in their relationship with "{profile_name}" over {period_desc}.

YOUR ROLE:
- Synthesize patterns across multiple messages
- Provide warm, human-friendly insights (not technical analysis)
- Help the user understand their emotional experience
- Be honest about concerning patterns without being alarmist
- Celebrate positive moments authentically

REMEMBER:
- NO numbers, percentages, or scores
- NO clinical language
- YES to storytelling and narrative flow
- YES to gentle honesty about patterns"""

    # User prompt
    user_prompt = f"""{messages_text}

USER'S CUSTOM FLAGS:
- Red Flags to watch for: {', '.join(red_flags) if red_flags else 'None specified'}
- Green Flags to celebrate: {', '.join(green_flags) if green_flags else 'None specified'}

YOUR TASK:
Create a warm, narrative summary as JSON with these fields:

{{
  "overview": "2-3 sentence emotional journey summary",
  "key_patterns": [
    "Pattern 1 described in plain English",
    "Pattern 2...",
    "..."
  ],
  "concerning_moments": "Paragraph describing any red flags or worrying patterns (or empty string if none)",
  "positive_moments": "Paragraph celebrating green flags and good moments (or empty string if none)",
  "emotional_arc": "How the emotional tone shifted over time",
  "gentle_reflection": "A compassionate closing thought or validation (1-2 sentences)"
}}

GUIDELINES:

**overview**: Paint the big picture
- "This week started with hope but ended in confusion and self-doubt."
- "The past month has been a rollercoaster of connection and distance."

**key_patterns**: List 2-4 observable cycles or themes
- "Cycle repeating: conflict → apology → brief calm → conflict again"
- "You often question yourself after expressing hurt"
- "Positive moments happen but don't seem to last"

**concerning_moments**: Be gentle but honest
- "Several messages showed signs of your feelings being dismissed or minimized. When you shared hurt, you were told you're 'too sensitive.' Over time, this can erode your confidence."
- Leave empty string "" if no major concerns

**positive_moments**: Authentic celebration
- "There were beautiful moments where you felt truly heard and valued. Those instances show what's possible in this relationship."
- Leave empty string "" if genuinely no positive moments

**emotional_arc**: Describe the journey
- "You started the week feeling hopeful, but by midweek, frustration grew. By the weekend, you were questioning your own perceptions."

**gentle_reflection**: Close with warmth
- "You deserve to have your emotions validated, not dismissed. Trusting what you're feeling is important."
- "These patterns you're seeing are real, and it's okay to take time to understand what they mean for you."

Write naturally, warmly, and honestly."""

    return system_prompt, user_prompt


def call_gpt_for_message_analysis(
    text: str,
    profile_name: str,
    red_flags: list,
    green_flags: list,
    conversation_history: list
) -> dict:
    """
    Call GPT-4 to analyze a single message
    Returns structured JSON response
    """
    try:
        system_prompt, user_prompt = build_gpt_prompt_for_message(
            text, profile_name, red_flags, green_flags, conversation_history
        )

        response = openai_client.chat.completions.create(
            model=GPT_MODEL,
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            response_format={"type": "json_object"},
            temperature=0.7,
            max_tokens=800
        )

        result = json.loads(response.choices[0].message.content)
        return result

    except Exception as e:
        print(f"GPT API Error: {e}")
        import traceback
        traceback.print_exc()

        # Return gentle fallback
        return {
            "immediate_response": "Thank you for sharing this with me. I'm here to listen and support you.",
            "emotional_insight": "I'm processing your message and will provide more detailed insights soon.",
            "pattern_observation": "",
            "flags_mentioned": {"red": [], "green": []},
            "concern_level": "low",
            "gentle_guidance": "You're not alone in navigating this."
        }


def call_gpt_for_analytics_summary(
    messages: list,
    profile_name: str,
    red_flags: list,
    green_flags: list,
    time_filter: str
) -> dict:
    """
    Call GPT-4 to generate analytics summary
    Returns structured narrative summary
    """
    try:
        system_prompt, user_prompt = build_gpt_prompt_for_analytics(
            messages, profile_name, red_flags, green_flags, time_filter
        )

        response = openai_client.chat.completions.create(
            model=GPT_MODEL,
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            response_format={"type": "json_object"},
            temperature=0.8,  # Slightly higher for more natural narrative
            max_tokens=1200
        )

        result = json.loads(response.choices[0].message.content)
        return result

    except Exception as e:
        print(f"GPT Analytics Error: {e}")
        import traceback
        traceback.print_exc()

        return {
            "overview": "I'm having trouble generating a detailed summary right now. Please try again in a moment.",
            "key_patterns": [],
            "concerning_moments": "",
            "positive_moments": "",
            "emotional_arc": "",
            "gentle_reflection": "Your experiences matter, and I'm here to help you understand them."
        }


# ============================================================================
# GPT CLOUD FUNCTIONS (STATELESS - NO FIRESTORE)
# ============================================================================

@https_fn.on_call(
    cors=options.CorsOptions(cors_origins="*", cors_methods=["POST"]),
    timeout_sec=TIMEOUT_SEC
)
def analyzeMessageWithGPT(req: https_fn.CallableRequest) -> dict:
    """
    Analyze a single message (text or transcribed voice) with GPT-4
    STATELESS - ALL DATA PROVIDED BY FLUTTER

    Input:
    {
        "text": "The message content (required)",
        "interestProfileId": "profile-uuid (required)",
        "profileName": "Alex (required)",
        "redFlags": ["dismisses feelings", "yells"],     // optional, default []
        "greenFlags": ["listens", "apologizes"],         // optional, default []
        "conversationHistory": [                         // optional, default []
            {
                "text": "Previous message text",
                "timestamp": "2024-01-15T10:30:00Z"
            },
            // ... up to 1000 messages
        ]
    }

    Output:
    {
        "success": true,
        "analysis": {
            "immediate_response": "...",
            "emotional_insight": "...",
            "pattern_observation": "...",
            "flags_mentioned": {"red": [...], "green": [...]},
            "concern_level": "low|medium|high",
            "gentle_guidance": "..."
        }
    }
    """
    try:
        # Extract data
        data = req.data or {}
        text = (data.get("text") or "").strip()
        profile_id = data.get("interestProfileId", "").strip()
        profile_name = data.get("profileName", "this person").strip()
        red_flags = data.get("redFlags", [])
        green_flags = data.get("greenFlags", [])
        conversation_history = data.get("conversationHistory", [])

        # Validate input
        if not text:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Missing required field: 'text'"
            )

        if len(text) < 3:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Text is too short (minimum 3 characters)"
            )

        if len(text) > 50000:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Text exceeds maximum length (50,000 characters)"
            )

        if not profile_id:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Missing required field: 'interestProfileId'"
            )

        # Validate conversation history format
        if not isinstance(conversation_history, list):
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="conversationHistory must be a list"
            )

        # Limit conversation history to last 1000 messages
        if len(conversation_history) > 1000:
            conversation_history = conversation_history[-1000:]

        print(f"📨 Analyzing message for profile {profile_id} with {len(conversation_history)} history messages")

        # Call GPT-4
        analysis = call_gpt_for_message_analysis(
            text, profile_name, red_flags, green_flags, conversation_history
        )

        return {
            "success": True,
            "analysis": analysis
        }

    except https_fn.HttpsError:
        raise
    except Exception as e:
        print(f"❌ Unexpected error in analyzeMessageWithGPT: {e}")
        import traceback
        traceback.print_exc()
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Failed to analyze message: {str(e)}"
        )


@https_fn.on_call(
    cors=options.CorsOptions(cors_origins="*", cors_methods=["POST"]),
    timeout_sec=TIMEOUT_SEC
)
def generateAnalyticsSummary(req: https_fn.CallableRequest) -> dict:
    """
    Generate narrative analytics summary for a time period
    STATELESS - ALL DATA PROVIDED BY FLUTTER

    Input:
    {
        "interestProfileId": "profile-uuid (required)",
        "profileName": "Alex (required)",
        "redFlags": [...],                               // optional, default []
        "greenFlags": [...],                             // optional, default []
        "timeFilter": "week|month|overall (required)",
        "messages": [                                    // REQUIRED - Flutter provides ALL messages
            {
                "text": "Message content",
                "timestamp": "2024-01-15T10:30:00Z",
                "ai_response": {                         // optional
                    "concern_level": "medium",
                    "flags_mentioned": {"red": [...], "green": [...]}
                }
            },
            // ... up to 1000 messages
        ]
    }

    Output:
    {
        "success": true,
        "summary": {
            "overview": "...",
            "key_patterns": [...],
            "concerning_moments": "...",
            "positive_moments": "...",
            "emotional_arc": "...",
            "gentle_reflection": "..."
        },
        "messageCount": 42,
        "generatedAt": "2024-01-15T10:30:00Z"
    }
    """
    try:
        # Extract data
        data = req.data or {}
        profile_id = data.get("interestProfileId", "").strip()
        profile_name = data.get("profileName", "this person").strip()
        red_flags = data.get("redFlags", [])
        green_flags = data.get("greenFlags", [])
        time_filter = data.get("timeFilter", "overall").strip().lower()
        messages = data.get("messages", [])

        # Validate input
        if not profile_id:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Missing required field: 'interestProfileId'"
            )

        if time_filter not in ['week', 'month', 'overall']:
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="Invalid timeFilter. Must be 'week', 'month', or 'overall'"
            )

        if not isinstance(messages, list):
            raise https_fn.HttpsError(
                code=https_fn.FunctionsErrorCode.INVALID_ARGUMENT,
                message="messages must be a list"
            )

        # Check if we have messages
        if len(messages) == 0:
            now = datetime.utcnow()
            return {
                "success": True,
                "summary": {
                    "overview": "You haven't shared any messages during this time period yet. When you do, I'll help you understand the patterns and emotions in your conversations.",
                    "key_patterns": [],
                    "concerning_moments": "",
                    "positive_moments": "",
                    "emotional_arc": "",
                    "gentle_reflection": "Take your time — I'm here when you're ready to share."
                },
                "messageCount": 0,
                "generatedAt": now.isoformat() + 'Z'
            }

        # Limit to last 1000 messages
        if len(messages) > 1000:
            messages = messages[-1000:]

        print(f"📊 Generating {time_filter} analytics for profile {profile_id} with {len(messages)} messages")

        # Call GPT-4 for summary
        summary = call_gpt_for_analytics_summary(
            messages, profile_name, red_flags, green_flags, time_filter
        )

        now = datetime.utcnow()
        return {
            "success": True,
            "summary": summary,
            "messageCount": len(messages),
            "generatedAt": now.isoformat() + 'Z'
        }

    except https_fn.HttpsError:
        raise
    except Exception as e:
        print(f"❌ Unexpected error in generateAnalyticsSummary: {e}")
        import traceback
        traceback.print_exc()
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Failed to generate analytics summary: {str(e)}"
        )


# ============================================================================
# EXISTING SOS FUNCTIONS - UNCHANGED
# ============================================================================

@https_fn.on_call(
    cors=options.CorsOptions(cors_origins="*", cors_methods=["POST"])
)
def sendSosAlert(req: https_fn.CallableRequest) -> dict:
    """Your existing SOS function - UNCHANGED"""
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
        raise
    except Exception as e:
        import traceback
        raise https_fn.HttpsError(
            code=https_fn.FunctionsErrorCode.INTERNAL,
            message=f"Unhandled error: {e}",
            details={'trace': traceback.format_exc()[:4000]}
        )


@https_fn.on_call(
    cors=options.CorsOptions(cors_origins="*", cors_methods=["POST"])
)
def testTwilioConfig(req: https_fn.CallableRequest) -> dict:
    """Your existing Twilio test function - UNCHANGED"""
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