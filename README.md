# Layro for agents

Give your agent a voiceover. Get back an edited Premiere Pro project with footage found for every scene.

https://github.com/user-attachments/assets/d46452d9-a01f-4ffb-840f-fa11de0fdf3e

[![skills.sh](https://skills.sh/b/layroai/layro-for-agents)](https://skills.sh/layroai/layro-for-agents) [![Listed on mcpservers.org](https://mcpservers.org/badge.svg)](https://mcpservers.org/servers/layroai/layro-for-agents)

[Layro](https://layro.ai) cuts a narration into scenes, finds a shot — a clip or an image — for each one, frames it, and packs a `.prproj` with everything on the timeline under your voice. This repository lets Claude Code, Cursor, Codex or any agent that reads skills do that for you from the terminal: you say "find footage for `voiceover.mp3`", the agent tells you the price, you say yes, and a zip lands in your folder.

We make Layro. It is a paid service; this repository is free and MIT-licensed.

## What you get back

A zip with:

- a Premiere Pro project with the shots laid on the timeline under your voiceover;
- the shot files themselves;
- `edit.json` — the same edit as data, and `AGENTS.md`, so your agent can keep working on the cut;
- `Sources.txt` — where each shot came from.

Horizontal video, narration in English or Russian. The footage Layro finds belongs to its owners: using it rightly is yours to answer for.

**Open one before you pay.** Three finished archives, each two to three minutes of narration, are free to download on the [order page](https://layro.ai/autosearch#order-samples) — no account needed. It is the same folder an order hands over.

## Install

**As a skill** (Claude Code, Cursor, Codex, and other agents that read skills):

```bash
npx skills add layroai/layro-for-agents
```

**As a Claude Code plugin** (the skill plus the Layro MCP server):

```
/plugin install layro --marketplace layroai/layro-for-agents
```

On Claude Code older than 2.1.275, in two steps: `/plugin marketplace add layroai/layro-for-agents`, then `/plugin install layro@layro`.

**MCP server only** — the same tools, in any MCP client:

```bash
claude mcp add --transport http --scope user layro https://app.layro.ai/api/mcp \
  --header "Authorization: Bearer $LAYRO_TOKEN"
```

In the [MCP Registry](https://registry.modelcontextprotocol.io) the server is `io.github.layroai/layro`.

## Set up, once

1. **Make an account** at [layro.ai](https://layro.ai).
2. **Top up a balance** at [layro.ai/autosearch?topup=1](https://layro.ai/autosearch?topup=1) — by card or crypto. No subscription is needed: you pay per order from the balance. (A paid plan works too.)
3. **Make a token**: avatar menu → Account settings → Integrations → New token. Put it in your environment:

   ```bash
   export LAYRO_TOKEN="layro_pat_…"
   ```

4. **Confirm once** that you will use only material you have the right to: Account settings → Integrations → Material from other sources → Confirm.

Your agent checks all of this itself and tells you which step is missing.

## Use

In your agent:

> Find footage for `voiceover.mp3` and give me the Premiere project.

Or step by step:

> What would footage for `narration.wav` cost in Layro? Don't order yet.

> Order it without the framing, and unpack the archive into `./edit` when it's ready.

> Where is my Layro order? Download it if it's done.

It sends the file, tells you the price in credits, and waits for your yes. The order takes minutes — longer for a longer recording — and the agent follows it and downloads the zip.

## How you pay

- One price for the whole order, set by the recording's length. The agent shows it before anything is charged (`recording_price`); the current price per minute is on the [order page](https://layro.ai/autosearch).
- It is charged in full only when the archive is ready. An order you stop earlier pays for the work done so far.
- A recording that is not narration — another language, almost no speech, music in place of a voice — is refused after Layro has heard it, and that listening is not refunded.
- Nothing is charged by this repository, by installing it, or by uploading a file.

## Without an agent

The same thing as one script — [`examples/order.sh`](examples/order.sh) (curl and jq):

```bash
./examples/order.sh voiceover.mp3
```

**In n8n** — a ready workflow, [`examples/n8n`](examples/n8n): a form takes the voiceover and the most credits the order may spend, and the workflow ends with the link to the archive.

Or call the HTTP API yourself: three calls and a download. The full reference, with Python, webhooks and every other tool (a script from a topic, a voiceover, a whole video), is at [layro.ai/developers](https://layro.ai/developers).

## Building on top of it

The API is plain HTTPS with a bearer token, an OpenAPI document at `https://app.layro.ai/api/v1/openapi.json`, idempotent starts (`request_id`), and signed webhooks when an order ends — enough to put it behind your own product or an n8n / Make flow. Write to support@layro.ai if you need volume.

## More from us

[mic-voice-chain](https://github.com/layroai/mic-voice-chain) — a free skill that has Claude set up real-time voice processing for a Windows microphone: noise suppression, a gate, a compressor and a limiter, in every app that records from it.

## Questions

Open an issue here, or write to support@layro.ai.
