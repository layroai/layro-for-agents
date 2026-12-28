# Footage for a voiceover, in n8n

A workflow that takes a voiceover through a form and ends with a link to the finished archive: a Premiere Pro project with a shot on the timeline for every scene, the shot files, `edit.json`, `AGENTS.md` and `Sources.txt`.

[`layro-footage.json`](layro-footage.json) — made and checked on n8n 3.7.6. It uses only built-in nodes.

## What it does

1. **Voiceover form** — you send the file and type the most credits this order may spend.
2. **Send the recording** — the file goes to Layro as the body of one request.
3. **Price it** — Layro answers the order's price and what the balance is short of. Costs nothing.
4. **Covered and within the ceiling?** — if the balance is short, or the price is over your number, the workflow stops here and says why. Nothing is ordered.
5. **Place the order** — the one step that spends credits.
6. **Follow the order** — asks for the status until the order ends. Each call waits for a change on Layro's side, so nothing is polled in a tight loop.
7. **The archive is ready** — `download_url`, `link_expires_at`, `price_credits`, `project`, `open_in_layro`.

An order that ends any other way — stopped, or a recording Layro could not take — stops the workflow with Layro's own words for what to do next.

## Set up

1. In Layro, once: [top up a balance](https://layro.ai/autosearch?topup=1), make an access token (avatar menu → Account settings → Integrations → New token), and confirm there that you use only material you have the right to.
2. In n8n: import `layro-footage.json` into a new workflow.
3. Create a credential of the type **Bearer Auth**, paste the token (`layro_pat_…`), and choose it in the four HTTP Request nodes.
4. Activate the workflow and open the form's production URL.

## What to know

- **The price** is one number for the whole order, set by the recording's length. It is charged in full only when the archive is ready; an order stopped earlier pays for the work done so far. The current price per minute is on the [order page](https://layro.ai/autosearch).
- **The recording** is spoken narration in English or Russian, 20 seconds to 60 minutes, up to 95 MB: MP3, M4A, WAV, or a video with sound. One in another language, with almost no speech, or with music in place of a voice is refused after Layro has heard it, and that listening is not refunded. A long WAV may be over your n8n's own upload limit — an MP3 or M4A of the same narration is taken just as well.
- **One order of an account runs at a time.** A second form sent meanwhile stops at "Place the order" with Layro's answer.
- **The link** is signed and lives about an hour. "Follow the order" gives a fresh one whenever it is run for the same project.
- **The archive is large** — hundreds of megabytes for a few minutes of narration. The workflow hands over the link and does not pull the file through n8n. To fetch it there, add an HTTP Request node with the response format File, on a self-hosted n8n that keeps binary data on disk.
- **The footage** Layro finds belongs to its owners: using it rightly is yours to answer for.

## Another way in

To feed it from a folder, a drive or another workflow, replace the form with your own trigger. "Send the recording" needs the file in a binary field named `Voiceover`; "Covered and within the ceiling?" reads the number from the form's field `Most credits to spend` — point it at your own.

To be told when an order ends without keeping an execution open, Layro can call a webhook of yours: see [layro.ai/developers](https://layro.ai/developers).
