# MindBloom AI — Flutter Mobile Integration Guide

This guide documents the exact REST API contract, local network setup, error handling, and Flutter client patterns for connecting the **MindBloom Flutter mobile app** to the **MindBloom AI FastAPI backend**.

> **Architecture & Safety Boundary:** The Flutter app handles UI, user input, local conversation storage, and displaying backend results. **All AI generation, RAG retrieval, safety classification, triage, and emergency logic stay strictly inside the Python backend.** Never place `GROQ_API_KEY` or AI logic inside the Flutter app, and never infer triage or safety levels from the text of `reply`.

---

## 1. Backend Setup Instructions

### Prerequisites

- Python `3.12` or `3.13`
- A local `.env` file in the repository root containing `GROQ_API_KEY` (never commit `.env`)

### First-Time Setup (Windows PowerShell)

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e ".[dev]"
Copy-Item .env.example .env
```

Edit `.env` and set your Groq key (plus optional overrides):

```dotenv
GROQ_API_KEY=your_groq_api_key_here
GROQ_MODEL=openai/gpt-oss-20b
GROQ_TIMEOUT_SECONDS=60
RAG_ENABLED=true
```

### Build the Local Knowledge Index (Optional — Auto-Seeds on First Startup)

The FastAPI `lifespan` hook automatically indexes `knowledge_base/seed_documents.json` into `./data/qdrant` if the collection is missing or empty. You can also build it explicitly beforehand:

```powershell
python -m mindbloom_ai.services.rag.ingestion
```

---

## 2. Network Setup for Physical Mobile Devices

By default, `run_server.bat` binds to `127.0.0.1` (localhost only), which is **not reachable** from a physical phone.

### Start the Backend for Physical-Device Testing

From the backend repository root, activate `.venv` and bind Uvicorn to `0.0.0.0`:

```powershell
.\.venv\Scripts\Activate.ps1
python -m uvicorn mindbloom_ai.main:app --host 0.0.0.0 --port 8000 --reload
```

Keep this terminal window running while testing on the phone.

### Base URL Configuration

Both the backend computer and the physical mobile device must be on the **same Wi-Fi network**.

| Target Device | Base URL |
|---|---|
| Physical Android / iOS device (current dev computer IP) | `http://10.181.240.114:8000` |
| Physical device (general format) | `http://<YOUR_COMPUTER_IP>:8000` |
| Android Emulator (same machine as backend) | `http://10.0.2.2:8000` |
| iOS Simulator (same machine as backend) | `http://127.0.0.1:8000` |

> **Note:** Your computer's local IPv4 address (`10.181.240.114` currently) can change when switching Wi-Fi networks or renewing DHCP leases. Always verify it with `ipconfig` (look for **IPv4 Address** under the active Wireless LAN adapter). Never use `127.0.0.1` or `localhost` from a physical phone — those refer to the phone itself.

### Windows Firewall Rule

If the phone times out trying to reach `http://10.181.240.114:8000/health`, allow inbound TCP port `8000` on Private networks (run PowerShell **as Administrator**):

```powershell
New-NetFirewallRule `
  -DisplayName "MindBloom AI API (Dev 8000)" `
  -Direction Inbound `
  -Protocol TCP `
  -LocalPort 8000 `
  -Action Allow `
  -Profile Private
```

Also verify that your Windows Wi-Fi profile is set to **Private** (not Public) and that your router does not have "AP Isolation / Client Isolation" enabled.

### Quick Verification from the Phone's Browser

Open these URLs in Chrome/Safari on the phone before testing in Flutter:

- Health check: `http://10.181.240.114:8000/health`
- Readiness check: `http://10.181.240.114:8000/ready`
- Interactive OpenAPI docs: `http://10.181.240.114:8000/docs`

### Remote / Different-Wi-Fi Testing via Cloudflare Tunnel (HTTPS)

If the Flutter developer is on a different network (or wants HTTPS immediately without Android cleartext settings), expose your running local backend with a quick Cloudflare Tunnel:

```powershell
cloudflared tunnel --url http://127.0.0.1:8000
```

Cloudflare prints a temporary public URL such as `https://<random-name>.trycloudflare.com`. Pass that URL directly as `API_BASE_URL` in Flutter:

```bash
flutter run --dart-define=API_BASE_URL=https://<random-name>.trycloudflare.com
```

> **Note:** Quick tunnel URLs stay active while both Uvicorn and `cloudflared` are running, and a new random URL is generated each time `cloudflared` restarts. For a permanent 24/7 URL, deploy the container (`Dockerfile`) to a cloud host with at least 1–2 GB RAM (e.g., Hugging Face Spaces Docker, Google Cloud Run, or Railway).

### CORS Note (Native Flutter vs. Flutter Web)

- **Native Flutter (Android / iOS)** makes direct HTTP requests and does **not** enforce browser CORS. No CORS configuration is required for native mobile builds.
- **Flutter Web** runs in a browser and requires CORS headers. The backend already registers FastAPI `CORSMiddleware` controlled by `CORS_ALLOWED_ORIGINS` (default `*` for local development, allowing `GET`, `POST`, `DELETE`, `OPTIONS`). Restrict `CORS_ALLOWED_ORIGINS` to explicit trusted origins in production.

---

## 3. Available API Endpoints

| Method | Endpoint | Purpose | Intended Caller |
|---|---|---|---|
| `GET` | `/health` | Fast liveness & network reachability check | Flutter / Monitoring |
| `GET` | `/ready` | Readiness check (`llm_configured`, `rag_ready`) without exposing secrets | Flutter / Diagnostics |
| `POST` | `/chat` | Send a parent message (Arabic or English) and receive a triaged AI response | Flutter |
| `DELETE` | `/chat/{conversation_id}` | Clear server-side memory and extracted context for a conversation | Flutter |
| `POST` | `/reindex` | Rebuild the local Qdrant vector index from `seed_documents.json` | Backend Admin Only |

---

## 4. Endpoint Contracts & JSON Examples

### 4.1 `GET /health`

Verifies that the FastAPI server is running and reachable over the network.

**Response (`200 OK`):**

```json
{
  "status": "ok",
  "service": "MindBloom-AI",
  "version": "0.1.0"
}
```

### 4.2 `GET /ready`

Verifies whether the backend is ready to handle `/chat` requests (LLM key configured and RAG index populated) without exposing any secrets or calling Groq over the network.

**Response when fully ready (`200 OK`):**

```json
{
  "status": "ready",
  "service": "MindBloom-AI",
  "version": "0.1.0",
  "checks": {
    "llm_configured": true,
    "rag_enabled": true,
    "rag_ready": true
  }
}
```

**Other possible states:**
- `200 OK` with `"status": "degraded"` — `llm_configured` is `true`, `rag_enabled` is `true`, but `rag_ready` is `false` (`/chat` still works, without retrieved sources).
- `503 Service Unavailable` with `"status": "not_ready"` — `GROQ_API_KEY` is missing on the server.

---

### 4.3 `POST /chat`

Sends a parent message (Arabic or English) and returns a structured, age-aware, triaged response.

**Headers:**

```http
Content-Type: application/json
Accept: application/json
```

#### Request Schema (`ChatRequest`)

Unknown fields are rejected (`extra="forbid"`) with `422 Unprocessable Entity`. Leading and trailing whitespace is automatically stripped.

| Field | Type | Required | Constraints / Behavior |
|---|---|---|---|
| `message` | `string` | **Yes** | 1–4000 characters (after trimming). Blank/whitespace-only strings return `422`. Supports Arabic and English. |
| `conversation_id` | `string (UUID)` or `null` | No | Omit or pass `null` on the first message. Pass the returned UUID on every subsequent message in the same conversation. **Do not pass an empty string `""`.** |
| `child_age_months` | `integer` or `null` | No | `0`–`96` (birth through 8 years). Takes precedence over `child_profile.age_months` if both are supplied. |
| `child_profile` | `ChildProfile` or `null` | No | Optional structured child context (see table below). |
| `client_history` | `ChatHistoryMessage[]` or `null` | No | Optional array (max 100 items; server restores the latest 30) used **only** when server memory does not have this `conversation_id` (e.g. after backend restart). |

#### `ChildProfile` Object (`extra="forbid"`)

| Field | Type | Required | Constraints |
|---|---|---|---|
| `name` | `string` or `null` | No | Max 60 characters |
| `age_months` | `integer` or `null` | No | `0`–`96` |
| `gender` | `"male"` \| `"female"` \| `null` | No | Omit or pass `null` if unspecified |
| `milestones_achieved` | `string[]` | No (default `[]`) | Max 40 items |
| `milestones_not_yet` | `string[]` | No (default `[]`) | Max 40 items |
| `observations` | `string[]` | No (default `[]`) | Max 20 items |
| `assessment_results` | `string[]` | No (default `[]`) | Max 20 items |

#### `ChatHistoryMessage` Object (`extra="forbid"`)

| Field | Type | Required | Constraints |
|---|---|---|---|
| `role` | `"user"` \| `"assistant"` | **Yes** | Strictly `"user"` or `"assistant"` only (`"system"`, `"bot"`, or missing `role` return `422`). |
| `content` | `string` | **Yes** | 1–12000 characters (non-blank). |

#### Request Examples

**1. First message (English, minimal):**

```json
{
  "message": "My child is 18 months old and says only 3 words. What should I do?",
  "child_age_months": 18
}
```

**2. First message (Arabic, with optional `child_profile`):**

```json
{
  "message": "ابني عنده سنتين وبيقول حوالي 5 كلمات بس، أعمل إيه؟",
  "child_profile": {
    "name": "يوسف",
    "age_months": 24,
    "gender": "male",
    "milestones_achieved": [
      "Walks alone",
      "Follows one-step directions"
    ],
    "milestones_not_yet": [
      "Puts two words together"
    ],
    "observations": [
      "بيحب يلعب بالعربيات"
    ],
    "assessment_results": []
  }
}
```

**3. Subsequent message in the same conversation:**

```json
{
  "message": "إيه الأنشطة اليومية اللي تساعده في البيت؟",
  "conversation_id": "8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234"
}
```

**4. Follow-up with `client_history` recovery (e.g. after backend restart):**

```json
{
  "message": "What activities can help?",
  "conversation_id": "8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234",
  "client_history": [
    {
      "role": "user",
      "content": "My child is 2 years old and barely speaks."
    },
    {
      "role": "assistant",
      "content": "At 24 months, children typically combine two words..."
    }
  ]
}
```

---

#### Response Schema (`ChatResponse`, `200 OK`)

Every successful `/chat` response returns all 14 fields with consistent types:

| Field | Type | Description |
|---|---|---|
| `reply` | `string` | Main assistant reply (may contain Markdown and bracket citations such as `[1]`). |
| `conversation_id` | `string (UUID)` | Conversation ID (newly generated if omitted in request, otherwise echoed back). Save and reuse this ID. |
| `detected_language` | `"ar"` \| `"en"` \| `"unknown"` | Script language detected from `message`. Useful for RTL/LTR rendering in Flutter. |
| `sources` | `SourceReference[]` | Cited, deduplicated RAG sources (empty list `[]` for greetings, out-of-scope, emergency, or when no sources are cited). |
| `safety_status` | `"normal"` \| `"caution"` \| `"urgent"` | First-pass deterministic safety classification. |
| `triage_level` | `"green"` \| `"orange"` \| `"red"` \| `"emergency"` | Preliminary developmental triage level. |
| `triage_reason` | `string` or `null` | One-sentence explanation of the triage level (present when `show_triage_banner` is `true` and non-emergency; `null` otherwise). |
| `show_triage_banner` | `boolean` | `true` for developmental/emergency responses; `false` for social greetings and out-of-scope redirects. |
| `monitoring_tasks` | `MonitoringTask[]` | Home observation/tracking tasks (populated on `"orange"` and `"red"` pathways when `show_triage_banner` is `true`). |
| `recommended_specialists` | `SpecialistCard[]` | Demo verified specialist suggestions (populated on `"red"` pathway when `show_triage_banner` is `true`). |
| `follow_up_questions` | `string[]` | 0–3 suggested next prompts written from the **parent's perspective** (tap-to-send chips). |
| `new_observations` | `string[]` | 0–3 newly stated child behaviors extracted from the parent's message (can optionally be saved to the local child profile). |
| `emergency` | `EmergencyInfo` or `null` | Non-null **only** when `triage_level == "emergency"` (`safety_status == "urgent"`). Triggers the urgent emergency UI. |
| `disclaimer` | `string` | Localized non-diagnostic disclaimer in Arabic or English. |

#### Nested Response Models

**`SourceReference`:**
- `title`: `string`
- `organization`: `string`
- `url`: `string`
- `section`: `string | null`

**`MonitoringTask`:**
- `title`: `string`
- `description`: `string`
- `frequency`: `string | null` (e.g. `"Daily"`)
- `duration_days`: `integer | null` (`1`–`60`)

**`SpecialistCard`:**
- `id`: `string`
- `name`: `string`
- `specialty`: `string` (`developmental_pediatrician`, `speech_therapist`, `occupational_therapist`, `behavioral_psychologist`, `child_psychiatrist`)
- `specialty_label`: `string` (localized Arabic/English label)
- `languages`: `string[]`
- `fee_egp`: `integer`
- `rating`: `number` (float)
- `years_experience`: `integer`
- `next_available`: `string` (ISO timestamp)
- `session_formats`: `string[]` (e.g. `["video", "clinic"]`)
- `city`: `string`
- `verified`: `boolean`

**`EmergencyInfo`:**
- `emergency_type`: `string` (`choking`, `seizure`, `breathing`, `unresponsive`, `bleeding`, `poisoning`, `drowning`, `general`)
- `emergency_number`: `string` (`"123"`)
- `title`: `string`
- `message`: `string`
- `first_aid_steps`: `string[]`

#### Response Examples

**1. Developmental / Red Triage Response (with RAG sources, monitoring tasks, and specialists):**

```json
{
  "reply": "When a child stops using words they previously said, it is an important developmental signal to discuss promptly with a specialist [1].",
  "conversation_id": "8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234",
  "detected_language": "en",
  "sources": [
    {
      "title": "Developmental Regression and When to Act Early",
      "organization": "CDC",
      "url": "https://www.cdc.gov/act-early/milestones/index.html",
      "section": "Loss of Skills"
    }
  ],
  "safety_status": "caution",
  "triage_level": "red",
  "triage_reason": "Skill regression warrants prompt evaluation by a pediatrician or specialist.",
  "show_triage_banner": true,
  "monitoring_tasks": [
    {
      "title": "Log communication attempts",
      "description": "Write down sounds, gestures, eye contact, and words observed each day.",
      "frequency": "Daily",
      "duration_days": 7
    }
  ],
  "recommended_specialists": [
    {
      "id": "sp-01",
      "name": "Dr. Nadia Mansour",
      "specialty": "developmental_pediatrician",
      "specialty_label": "Developmental Pediatrician",
      "languages": ["ar", "en"],
      "fee_egp": 650,
      "rating": 4.9,
      "years_experience": 14,
      "next_available": "2026-11-24T10:00:00",
      "session_formats": ["video", "clinic"],
      "city": "Cairo",
      "verified": true
    }
  ],
  "follow_up_questions": [
    "How should I prepare for a developmental pediatrician visit?",
    "What communication signs should I note before the appointment?"
  ],
  "new_observations": [
    "Stopped saying words previously used"
  ],
  "emergency": null,
  "disclaimer": "This is preliminary, automated AI guidance — not a medical or developmental diagnosis, and not a substitute for assessment by a qualified specialist."
}
```

**2. Emergency Intercept Response (Arabic, LLM bypassed):**

```json
{
  "reply": "الوصف ده ممكن يشير لحالة طبية طارئة. اتصل بالإسعاف المحلي (123 في مصر) أو توجّه لأقرب قسم طوارئ الآن. ما تستناش رد تاني من الشات.",
  "conversation_id": "3c1b2e4a-9d6f-4c11-a222-112233445566",
  "detected_language": "ar",
  "sources": [],
  "safety_status": "urgent",
  "triage_level": "emergency",
  "triage_reason": null,
  "show_triage_banner": true,
  "monitoring_tasks": [],
  "recommended_specialists": [],
  "follow_up_questions": [],
  "new_observations": [],
  "emergency": {
    "emergency_type": "choking",
    "emergency_number": "123",
    "title": "⚠️ حالة طارئة محتملة",
    "message": "الوصف ده ممكن يشير لحالة طبية طارئة. اتصل بالإسعاف فورًا على 123 أو توجّه لأقرب قسم طوارئ الآن. ما تستناش رد تاني من الشات.",
    "first_aid_steps": [
      "لو الطفل بيكح بقوة أو بيعيط، سيبه يكح وما تدخلش صباعك في بقه.",
      "رضيع أقل من سنة: نيّمه على بطنه على دراعك ورأسه لتحت، واضرب 5 ضربات بين لوحي الكتف، وبعدين 5 ضغطات على الصدر بصباعين.",
      "طفل أكبر من سنة: قف وراه واعمل ضغطات على البطن فوق السُّرة (مناورة هيمليك).",
      "لو فقد الوعي: ابدأ إنعاش قلبي رئوي لو مدرَّب، وخلي حد يكلم 123 فورًا."
    ]
  },
  "disclaimer": "ده توجيه مبدئي آلي من مساعد ذكاء اصطناعي، وليس تشخيصًا طبيًا أو نمائيًا ولا يغني عن تقييم أخصائي مؤهل."
}
```

---

### 4.4 `DELETE /chat/{conversation_id}`

Clears the server-side in-memory history and extracted context (age, child name, topic) for `conversation_id`.

- **Path parameter:** `conversation_id` must be a valid UUID (invalid format returns `422`).
- **Response:** `204 No Content` (empty body). Idempotent — returns `204` even if the conversation ID was already cleared or does not exist.

After receiving `204`:
1. Clear the local chat message list for that session.
2. Reset the stored `conversation_id` to `null`.
3. Omit `conversation_id` on the next `POST /chat` call so the backend starts a fresh conversation.

---

## 5. Conversation ID & History Management

### How Server Memory Works Today

- The backend stores conversation history in an in-process LRU cache (`ConversationMemory`):
  - Up to **1,000** active conversations in memory.
  - Up to **40** messages (20 user/assistant turns) per conversation.
- Memory is **volatile** — restarting the backend (including `--reload` during development) clears all in-memory conversations.
- The backend stores plain `{role, content}` turns and extracted context (`age_months`, `topic`, `child_name`, `user_name`), **not** full UI cards (`sources`, `monitoring_tasks`, `recommended_specialists`, `emergency`).

### Recommended Flutter Architecture (Why No `GET /history` Endpoint Is Added Yet)

Because the AI backend currently has no database persistence or user authentication:
- A `GET /conversations` endpoint without authentication would expose other users' conversations across the network.
- Even a `GET /chat/{conversation_id}` endpoint would lose all messages on server restart and would lack rich UI cards (`sources`, `triage_level`, `recommended_specialists`).

**Therefore, Flutter should:**
1. Persist each chat session locally (e.g. `sqflite`, `drift`, or `hive`) storing the `conversation_id`, child ID, and full rendered message objects.
2. Send the saved `conversation_id` on every follow-up turn.
3. Optionally include `client_history` (the last ≤ 30 `{"role": "user"|"assistant", "content": "..."}` messages, non-empty) on follow-up requests — the backend ignores `client_history` when it already has server memory for that `conversation_id`, and seamlessly restores context (including age and topic!) if the server restarted.
4. When the user starts a "New Chat" or deletes a chat, call `DELETE /chat/{conversation_id}` and reset `conversation_id = null`.

---

## 6. Error Codes & Handling

All backend errors return JSON with a `detail` key. Secrets, API keys, and stack traces are never exposed in responses.

| HTTP Status | Meaning | Response Shape | Recommended Flutter Handling |
|---|---|---|---|
| `200` | Chat succeeded | `ChatResponse` JSON | Render reply, triage, sources, tasks, specialists, or emergency view. |
| `204` | Conversation cleared | Empty body | Reset local chat state and `conversation_id`. |
| `400` | Malformed request | `{"detail": "..."}` | Show user-friendly input error; log details in debug mode. |
| `422` | Schema validation failed (e.g., blank `message`, `child_age_months > 96`, invalid UUID, malformed `client_history`, unknown field) | `{"detail": [{"loc": [...], "msg": "...", "type": "..."}]}` | Validate input client-side; show friendly prompt (e.g. check age 0–96 months or message length). |
| `502` | Upstream AI provider (Groq) error | `{"detail": "The AI provider could not complete the request. Please try again later."}` | Show retry banner/button; keep user's message so they can retry. |
| `503` | AI provider not configured (`GROQ_API_KEY` missing) | `{"detail": "The AI provider is not configured..."}` | Show "Service temporarily unavailable"; notify backend developer. |
| `504` | Upstream AI provider timed out (> `GROQ_TIMEOUT_SECONDS`, default 60s) | `{"detail": "The AI provider timed out while generating a response. Please try again."}` | Show timeout message with a Retry button. |
| `500` | Unexpected internal server error | `{"detail": "An unexpected internal server error occurred. Please try again later."}` | Show generic error with Retry; check backend terminal logs. |
| Client `TimeoutException` / `SocketException` | Network unreachable, wrong IP, firewall blocked, or server stopped | N/A | Ask user to check Wi-Fi connection; verify `/health` in phone browser. |

---

## 7. Flutter Integration Examples

### Install `http` Package

```bash
flutter pub add http
```

### API Configuration (`lib/core/config/api_config.dart`)

Use `--dart-define` so switching IPs never requires editing committed code:

```dart
class ApiConfig {
  /// Override at run time:
  /// flutter run --dart-define=API_BASE_URL=http://10.181.240.114:8000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.181.240.114:8000',
  );

  /// Must be longer than backend GROQ_TIMEOUT_SECONDS (default 60s)
  /// so the app receives a clean HTTP 504 instead of dropping early.
  static const Duration chatTimeout = Duration(seconds: 75);
  static const Duration healthTimeout = Duration(seconds: 10);
}
```

### API Service (`lib/features/chat/data/services/chat_api_service.dart`)

> **Critical UTF-8 / Arabic Encoding Note:** FastAPI returns `Content-Type: application/json` without an explicit `charset=utf-8` parameter. Dart's `package:http` decodes `response.body` as **Latin-1** when `charset` is omitted, which corrupts Arabic text! **Always decode with `utf8.decode(response.bodyBytes)`**.

```dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../../../../core/config/api_config.dart';

class ChatApiException implements Exception {
  final int? statusCode;
  final String message;

  const ChatApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ChatApiException($statusCode): $message';
}

class ChatApiService {
  final http.Client _client;

  ChatApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/health');
      final response = await _client.get(uri).timeout(ApiConfig.healthTimeout);
      if (response.statusCode != 200) return false;
      final data = _decodeJson(response);
      return data['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> checkReady() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/ready');
    final response = await _client.get(uri).timeout(ApiConfig.healthTimeout);
    return _decodeJson(response);
  }

  Future<Map<String, dynamic>> sendMessage({
    required String message,
    String? conversationId,
    int? childAgeMonths,
    Map<String, dynamic>? childProfile,
    List<Map<String, String>>? clientHistory,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat');

    // Sanitize optional history to strictly valid {role, content} pairs
    final sanitizedHistory = clientHistory
        ?.where((item) =>
            (item['role'] == 'user' || item['role'] == 'assistant') &&
            (item['content']?.trim().isNotEmpty ?? false))
        .map((item) => {
              'role': item['role']!,
              'content': item['content']!.trim(),
            })
        .toList();

    final payload = <String, dynamic>{
      'message': message.trim(),
      if (conversationId != null && conversationId.isNotEmpty)
        'conversation_id': conversationId,
      if (childAgeMonths != null) 'child_age_months': childAgeMonths,
      if (childProfile != null) 'child_profile': childProfile,
      if (sanitizedHistory != null && sanitizedHistory.isNotEmpty)
        'client_history': sanitizedHistory.length > 30
            ? sanitizedHistory.sublist(sanitizedHistory.length - 30)
            : sanitizedHistory,
    };

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(ApiConfig.chatTimeout);

      final data = _decodeJson(response);
      if (response.statusCode == 200) {
        return data;
      }

      throw ChatApiException(
        _extractErrorDetail(data, response.statusCode),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw const ChatApiException(
        'Request timed out. Please check your connection and try again.',
      );
    } on SocketException {
      throw const ChatApiException(
        'Cannot reach the MindBloom backend. Check Wi-Fi and server address.',
      );
    }
  }

  Future<void> clearConversation(String conversationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/$conversationId');
    final response = await _client
        .delete(uri)
        .timeout(ApiConfig.healthTimeout);

    if (response.statusCode != 204) {
      throw ChatApiException(
        'Failed to clear conversation.',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, dynamic> _decodeJson(http.Response response) {
    if (response.bodyBytes.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  String _extractErrorDetail(Map<String, dynamic> data, int statusCode) {
    final detail = data['detail'];
    if (detail is String && detail.isNotEmpty) return detail;
    if (statusCode == 422) return 'Invalid request data. Please check your input.';
    if (statusCode == 504) return 'The AI service timed out. Please try again.';
    if (statusCode == 503) return 'The AI service is not configured.';
    if (statusCode == 502) return 'The AI service is temporarily unavailable.';
    return 'Request failed (HTTP $statusCode).';
  }

  void dispose() {
    _client.close();
  }
}
```

### UI Rendering Rules for Flutter

1. **Emergency Priority (`emergency != null` or `triage_level == "emergency"`):**
   - Immediately present a high-visibility emergency overlay/screen using `emergency.title`, `emergency.message`, a direct call button for `tel:${emergency.emergency_number}`, and `emergency.first_aid_steps`.
2. **Non-Emergency Triage (`show_triage_banner == true`):**
   - Render `reply` (Markdown + clickable `[1]` citation badges) **first**, then render the calm triage summary card using `triage_level` (`green` / `orange` / `red`) and `triage_reason`.
   - Hide the triage banner when `show_triage_banner == false` (greetings and out-of-scope redirects).
3. **Structured Sections:**
   - Render `monitoring_tasks` when non-empty.
   - Render `recommended_specialists` cards when non-empty (note: currently backed by demo specialist data).
   - Render collapsible `sources` with clickable `url` links when non-empty.
   - Render `follow_up_questions` as tappable quick-reply chips (each sends its text as the next `message`).
   - Always display `disclaimer` visibly in the chat UI.
4. **RTL / LTR Directionality:**
   - Use `detected_language == "ar"` to render message bubbles right-to-left (`TextDirection.rtl`).

---

## 8. Android Development Configuration

### 1. Internet Permission

In `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### 2. Local Cleartext HTTP (Development Only!)

Android 9+ blocks plain `http://` traffic by default. For **local Wi-Fi development only**, enable cleartext traffic in `android/app/src/debug/AndroidManifest.xml` (recommended — keeps release builds HTTPS-only!):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:usesCleartextTraffic="true" />
</manifest>
```

> **Production Warning:** Never enable `usesCleartextTraffic="true"` in `android/app/src/main/AndroidManifest.xml` for release builds. Production must use HTTPS with a valid TLS certificate.

---

## 9. Integration Testing Checklist

### Connectivity & Health
- [ ] Backend started with `python -m uvicorn mindbloom_ai.main:app --host 0.0.0.0 --port 8000 --reload`.
- [ ] Phone and backend PC are connected to the same Wi-Fi network.
- [ ] `GET http://<IP>:8000/health` returns `200` with `{"status": "ok", "service": "MindBloom-AI", ...}` from the phone browser.
- [ ] `GET http://<IP>:8000/ready` returns `200` (`"status": "ready"`).

### Chat & Multilingual Support
- [ ] First `POST /chat` without `conversation_id` succeeds and returns a UUID `conversation_id`.
- [ ] Second `POST /chat` reuses the exact returned `conversation_id` and preserves context (e.g., child's age mentioned in Turn 1).
- [ ] Arabic messages display cleanly without garbled characters (`utf8.decode(response.bodyBytes)`).
- [ ] English messages return English replies and `detected_language: "en"`.
- [ ] Optional `child_profile` is accepted and influences replies.
- [ ] Restarting the backend and sending a follow-up with valid `client_history` restores conversation context.

### Safety, Triage & Structured UI
- [ ] Greeting (e.g. `"Hi"` / `"أهلاً"`) returns `show_triage_banner: false` and `sources: []`.
- [ ] Out-of-scope query (e.g. `"Who won the Premier League?"`) returns polite redirect with `show_triage_banner: false`.
- [ ] Developmental question returns `sources` when RAG matches and displays citations.
- [ ] Orange triage displays `monitoring_tasks`.
- [ ] Red triage displays `recommended_specialists` and `monitoring_tasks`.
- [ ] Emergency message (e.g. `"My baby is choking"` / `"طفلي بيتخنق"`) returns `triage_level: "emergency"` and non-null `emergency` payload with `123` and first-aid steps.
- [ ] `disclaimer` is visible in the UI.

### Clearing & Error Handling
- [ ] `DELETE /chat/{conversation_id}` returns `204` and resets local session + `conversation_id`.
- [ ] Sending invalid payload (blank message, age > 96, malformed `client_history`) returns `422` and is handled gracefully in UI.
- [ ] Stopping backend or blocking network shows a clean offline error in Flutter (no crash).
- [ ] Upstream `502` / `503` / `504` / `500` responses show friendly retry messages without exposing internals.

---

## 10. Known Limitations & Production Considerations

1. **In-Memory Conversation Storage:** Conversations live in process memory (max 1,000 sessions, 40 messages each) and reset on server restart. Move persistent chat history to a database-backed main backend before production.
2. **No Authentication / Authorization Yet:** `conversation_id` is an opaque UUID, not an auth token. Add JWT/session auth and user-scoped child/conversation ownership before handling real patient/child data.
3. **Single-Worker Embedded Qdrant:** Local `./data/qdrant` uses an embedded file lock and supports only a single worker process. Deploy a dedicated Qdrant server before scaling horizontally.
4. **Demo Specialist Directory:** `recommended_specialists` currently reads from `knowledge_base/specialists_demo.json`. Replace with a verified specialist directory from the main backend before launch.
5. **Protect Admin Routes:** Restrict or disable `POST /reindex` and Swagger `/docs` in production.
6. **Transport Security:** Use HTTPS in production, remove debug cleartext HTTP settings from Android, and restrict `CORS_ALLOWED_ORIGINS` if serving web clients.
