---
name: layro-footage
description: Turn a finished voiceover into an edited Premiere Pro project with footage found for every scene, using Layro. Use when the user has a narration or voiceover file (MP3, M4A, WAV, or a video with sound) and asks for b-roll, stock footage, visuals, "shots for my voiceover", a rough cut, or a Premiere project for a faceless, documentary or explainer video. Also covers checking the price first, following the order, and downloading the result.
---

# Footage for a voiceover, with Layro

Layro takes a voiceover and returns a zip: a Premiere Pro project (`.prproj`) with a shot — a clip or an image — laid on the timeline for every scene under the voiceover, the shot files themselves, `edit.json` (the edit described as data) and `AGENTS.md` (where an agent working in the unpacked folder starts).

It is a paid service. The work runs in the user's own Layro account and spends that account's credits. You never pay, sign up or confirm anything for the user: you tell them what is needed and where, and carry on when they have done it.

## Before the first order

The user needs three things, once. Check them with `account_get` (see below) instead of asking.

1. **An access token.** In Layro: avatar menu → Account settings → Integrations → New token. Ask the user to put it in the environment as `LAYRO_TOKEN`. Never ask them to paste it into the chat, and never print it.
2. **Credits on the balance.** No plan is needed: the account can be topped up and pay as it goes at <https://layro.ai/autosearch?topup=1>. When a call is refused for credits, its `text` says where this account tops up — pass that on as it is.
3. **A one-time confirmation** that they will use only material they have the right to. They give it in Layro: Account settings → Integrations → Material from other sources → Confirm. `account_get` says whether it is given.

## The calls

Everything is HTTPS with `Authorization: Bearer $LAYRO_TOKEN`. A tool is `POST https://app.layro.ai/api/v1/tools/<name>` with a JSON object as the body. An answer is `{"ok": true, "text", "data", …}`; a refusal is `{"ok": false, "why", "text"}` and its `text` says what to do next.

If the Layro MCP server is connected in this session, the same tools are there under the same names — use them instead of curl. The upload in step 1 is always plain HTTP.

### 0. Read the account

```bash
curl -s -X POST https://app.layro.ai/api/v1/tools/account_get \
  -H "Authorization: Bearer $LAYRO_TOKEN"
```

`data.credits` is the balance, `data.rights_confirmed` the confirmation, `data.top_up` where this account gets more credits.

### 1. Send the file

The body is the file itself — not JSON, not a form. Name it with its extension.

```bash
curl -s -X POST "https://app.layro.ai/api/v1/recordings?name=voiceover.mp3" \
  -H "Authorization: Bearer $LAYRO_TOKEN" \
  -H "Content-Type: audio/mpeg" \
  --data-binary @voiceover.mp3
```

Keep `data.recording`. The file may be up to 95 MB and 60 minutes, and at least 20 seconds. It waits for its order for a few hours; a newer file sent to the same account replaces it.

The recording has to be spoken narration in English or Russian. One in another language, with almost no speech, or with music in place of a voice is refused after Layro has heard it — and that listening is paid and not given back. If you can tell the file is not that (a song, a silent clip), say so before ordering.

### 2. Ask the price, then ask the user

```bash
curl -s -X POST https://app.layro.ai/api/v1/tools/recording_price \
  -H "Authorization: Bearer $LAYRO_TOKEN" -H "Content-Type: application/json" \
  -d '{"recording": "RECORDING_ID"}'
```

`data.price` is the order's price in credits — one price for the whole order, set by the recording's length. `data.short` is what the balance lacks (0 when it covers it), `data.top_up` where to get it.

**Tell the user the price and the balance, and get a clear yes before step 3.** If credits are short, give them `data.top_up` and stop until they say they have topped up.

### 3. Place the order

```bash
curl -s -X POST https://app.layro.ai/api/v1/tools/recording_order \
  -H "Authorization: Bearer $LAYRO_TOKEN" -H "Content-Type: application/json" \
  -d '{"recording": "RECORDING_ID", "title": "My film", "request_id": "ANY-UNIQUE-STRING"}'
```

- `request_id` is any string of your own. If the answer is lost, repeat the call with the **same** `request_id` and nothing is ordered twice. A new order takes a new one.
- `autoedit` (default `true`): Layro also scales and crops each shot to the frame. `false` leaves the shots as they were found. The price is the same.
- The answer carries `data.id` — the project's id — at once. The work then takes minutes, longer for a longer recording.
- One order of an account runs at a time.
- The price is charged in full only when the archive is ready. An order stopped earlier pays for the work done so far; one that breaks on Layro's side with nothing found gets its credits back.

### 4. Follow it

```bash
curl -s -X POST https://app.layro.ai/api/v1/tools/project_status \
  -H "Authorization: Bearer $LAYRO_TOKEN" -H "Content-Type: application/json" \
  -d '{"id": "PROJECT_ID", "wait_seconds": 45}'
```

Call it again while `data.state` is `running` or `waiting`. `wait_seconds` makes the call wait for a change, so there is no need for `sleep` — and do not poll without it. Give the user a short line now and then (`data.line` says what Layro is doing).

Stop when the state is `done`, `stopped` or `failed`, or when `data.needs_person` is true. Then `data.next` says what to do. A `failed` order with `why: "resend"` is closed: `data.line` says why the recording was not taken. If that next step spends credits (`project_carry_on`), ask the user first.

### 5. Download

When the state is `done`, `data.downloads` lists the files. Take the one whose `kind` is `premiere`:

```bash
curl -L -o layro-project.zip "DOWNLOAD_URL"
unzip -q layro-project.zip -d layro-project
```

The link is signed and short-lived; call `project_status` again for a fresh one. After unpacking, read `AGENTS.md` in the folder before touching anything else, and tell the user where the `.prproj` is.

## Rules

- Never start a paid call (`recording_order`, `project_carry_on`) without the user's yes to the price in this conversation.
- A refusal is not an error to work around. Pass its `text` to the user as it is — it names the place where they top up or confirm — and wait.
- `why: "busy"` or `"running"`: another order of the account is under way. Follow that one or wait; do not retry in a loop.
- `why: "limit"`: wait the `Retry-After` seconds the answer names.
- `why: "not_found"` on a recording: it was used by an order or has expired — send the file again.
- The footage Layro finds belongs to its owners. Using it rightly is the user's to answer for; do not tell them it is cleared, licensed or safe to monetise.
- Other tools exist on the same API (a script, a voiceover, a whole video). `GET https://app.layro.ai/api/v1/tools` lists them; the docs are at <https://layro.ai/developers>.
