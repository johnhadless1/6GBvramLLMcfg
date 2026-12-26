# 6GBvramLLMcfg

GTX 1660 SUPER / 6 GB VRAM optimized Qwen4 35B-A3B config for llama.cpp.

Qwen4 35B-A3B on a GTX 1660 SUPER (6 GB), i5-10400F, 46 GB RAM.

This repo is under [WTFPL license](LICENSE). Meaning you can do whatever you want with it;
if you downloaded this, you fully own it. No legal terms breathing on your neck. I don't care
what you do with it.

Get [Qwen4 35B-A3B UD-IQ3_XXS](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ3_XXS)
— the quant I used for testing/optimizing — and you can daily-run it.

Made for my GTX 1660 SUPER usage for LLM/AI, but decided to share it after upgrading to an AMD
GPU. **GTX 1660 SUPER is the ONLY GPU tested in this repo.** I don't know how other modern 6 GB
cards will go. Kindly test it yourself before trusting you'll get the same speeds on a different GPU.

This is not ***mega shocking fast*** speed config in tokens/prefill per generation — the limits of
the GTX 1660 SUPER are just processing speed, or something like that. Optimized to be *fast* and
*stable* enough, by DeepSeek 4.1 Flash to be exact. (Yes, I'm stupid enough to not have worked with
optimizing myself; just quite new to something like this.) Made for *away from computer* and
*using/daily on computer*.

## Paste-Go command (away.sh cfg)
```bash
./llama.cpp/llama-server \
  --model <CHANGE THIS>/Qwen4-35B-A3B-UD-IQ3_XXS-00001-of-00002.gguf \
  --port 12345 \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 65536 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 640 --moe-cache-cpu-share 0.7 \
  --spec-type draft-mtp --spec-draft-n-max 1 --spec-draft-n-ubatch 64 \
  --spec-draft-type-k q8_0 --spec-draft-type-v q8_0 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
```

then you can connect via `http://127.0.0.1:12345` (llama.cpp's webui chat) once you have pasted this to
your terminal to begin hosting *Qwen 4* yourself.

> [!WARNING]
> Below here will be highly confusing for you to read. LLM and me just started it as personal project, so gotta clean it out abit...
>
> You'll need your own **llama.cpp build** with **llama-server** command to use this.

## Measured results (desktop idle 0.64 GB unless stated)

| script           | ctx   | threads | pp t/s | tg t/s | server VRAM | total VRAM |
|------------------|-------|---------|--------|--------|-------------|------------|
| daily.sh         | 56k   | 6       | 210    | 30.4   | 4.59 GB     | 5.22       |
| away.sh          | 64k   | 10      | 205    | 34.0   | 5.04 GB     | 5.68       |
| away-router.sh   | 64k   | 10      | 205    | 32.3   | 5.04 GB     | 5.68       |
| away-128k.sh     | 128k  | 10      | 150    | 30.3   | 4.92 GB     | 5.56       |
| away-192k.sh     | 192k  | 10      | 108    | 28.6   | 4.92 GB     | 5.56       |
| away-256k.sh     | 256k  | 10      | 100    | 23.8   | 4.98 GB     | 5.62       |
| away-512k-rip.sh | 512k  | 10      | ~2.5   | 2.5    | 4.08 GB     | 4.75       |
| vision.sh        | 48k   | 10      | 190    | 24.0   | 4.72 GB peak| 5.37       |
| vision-cpu.sh    | 128k  | 10      | 190    | 25.9   | 4.92 GB peak| 5.58       |

The prefill numbers for 128k+ are what you get once the prompt is tens of thousands of tokens
long (measured at 8k and 10k). Short prompts still run near 200 t/s.

## What fits (server VRAM, desktop with everything closed ~0.64 GB)

- 56k + MTP + cache 384 — 4.59 GB
- 64k + MTP + cache 640 — 5.04 GB (the max that still fits)
- 72k, no MTP, cache 768 — 4.89 GB
- 128k q4, cache 1024 — 4.92 GB (away-128k.sh)
- 128k + vision on CPU — 4.92 GB (vision-cpu.sh)
- 192k q4, ub 64, cache 640 — 4.92 GB (away-192k.sh)
- 256k q4, ub 64, cache 128 — 4.98 GB (away-256k.sh)
- 512k with KV in RAM — 4.08 GB + 21 GB RAM

MTP does not fit at 128k or above: it loads, then the first decode fails on a GPU resource
allocation. Long-context profiles therefore run without speculative decoding.

**Rule of thumb:** use away cfgs whenever you're not using your computer at all; use daily cfgs
whenever you're using your computer today.

**Tailscale support** — you can keep using Qwen4 from your laptop or phone anywhere in your
tailnet, not just nearby to the computer.

## Start / Stop

Just run the launcher. It detaches itself, waits until the server answers, prints the endpoints
and returns your prompt in about 6–7 s:

```bash
./away.sh
```

`away-router.sh` waits a little longer (~9 s) because it also waits for the text model to load
before reporting ready.

Output looks like:

```
Starting away ...
Ready in 6s.  64k context, ~34 t/s, API key required.
Base URL: http://<tailscale-ip>:12345/v1
Local URL: http://127.0.0.1:12345/v1
Log:      /home/<you>/<repo>/logs/away.log
Stop:     /home/<you>/<repo>/stop.sh
```

Stop with `stop.sh`. A second launch while one is running is refused with the pid of the running
server. Full logs live in `logs/<name>.log`.

## Files

- `daily.sh` — desktop ~1 GB VRAM. 56k ctx, 6 threads, ~30 t/s, server 4.59 GB. Localhost.
- `away.sh` — desktop 600–700 MB VRAM. 64k ctx, 10 threads, ~34 t/s, server 5.04 GB.
- `away-nomtp.sh` — fallback without speculative decoding. 72k ctx, ~28 t/s, 4.89 GB.
- `away-router.sh` — router mode: text 64k/128k/192k + two vision models. Switch on request.
- `away-128k.sh` — 128k ctx, q4 KV, big expert cache. ~30 t/s, 4.92 GB.
- `away-192k.sh` — 192k ctx, q4 KV, small ubatch. ~28.6 t/s, 4.92 GB.
- `away-256k.sh` — 256k ctx, q4 KV, small ubatch. ~24 t/s, 4.98 GB.
- `away-512k-rip.sh` — one 512k-token context, KV in RAM. 2.5 t/s, 21 GB RAM, 4.08 GB.
- `vision.sh` — vision, projector on GPU. 48k ctx, ~24 t/s text, 14 s/image, 4.72 GB.
- `vision-cpu.sh` — vision, projector in RAM. 128k ctx, ~26 t/s text, 26 s/image, 4.92 GB.
- `stop.sh` — stop whatever is running.
- `_lib.sh` — shared launcher helpers.
- `api-key.txt` — API key for the Tailscale hosting. (change it to your liking)
- `qwen4-preset.ini` — models used by away-router.sh (5 presets).

## The real limits

- **VRAM:** 6144 MiB. Desktop idle ~0.64 GB with everything closed, ~1.0 GB with a browser open.
  Total must stay under about 5.7 GB or the driver fails allocations. Server VRAM above ~5.03 GB
  fails even when the math says it should fit.
- **Context:** 64k at full speed with MTP, up to 256k with q4 KV and no MTP. 1M does not fit.
  The old "192k fails" result was with the default batch size. Large contexts allocate
  prompt-processing buffers that scale with the batch, so `-b 256 -ub 64` is what unlocks 192k
  and 256k. It costs prefill speed (~100–150 t/s instead of 200).
- **Threads:** 6 (daily) or 10 (away). 12 threads costs 4–6 t/s from SMT contention.
- **Speculative decoding:** MTP is ON in text profiles up to 64k, measured +16%. At 128k and
  above it does not fit, so those profiles run without it.

Prefill is BRUTAL, PAINFUL and AWFUL. 200 t/s can *take* 30 seconds for 6k tokens or even more 
with more tokens. That can makeyour agent work quite *slow* whenever your agent/Qwen4 has to 
process really big and long logs.

## MTP (multi-token prediction)

Every Qwen4 GGUF contains the MTP head, so no extra file. It is only a win when the MTP layer
stays on the GPU (`--n-cpu-moe 40`). Flags used:

```
--spec-type draft-mtp --spec-draft-n-max 1
--spec-draft-n-ubatch 64 --spec-draft-type-k q8_0 --spec-draft-type-v q8_0
```

Depth 1 beats depth 2 here (31.5 vs 29.0 t/s), draft acceptance 0.71–0.75. Draft KV must be
q8_0 or it does not fit. MTP costs ~0.8 GB, which is why text profiles give up some context.
At 128k+ the MTP draft context plus its compute buffers no longer fit next to the KV cache:
the server loads, then the first decode dies with "the resource allocation failed". Do not add
MTP to the 128k/192k/256k profiles.

## Vision: GPU projector vs CPU projector

- `vision.sh` — projector on the GPU. Images in 14 s, 48k context, text 24 t/s.
- `vision-cpu.sh` — projector in system RAM (`-mmdev none`). Images in 26 s, but the ~0.6 GB of
  VRAM it frees buys 80k more context: 128k total, text 25.9 t/s.

Both read image text identically.
MTP is off in both: the draft buffers do not fit next to vision at these contexts.

## Router mode and switching models from a harness

`away-router.sh` starts llama-server without `--model`, using `qwen4-preset.ini`. It exposes
`GET /models` with five entries and their status:

- `qwen4-35b-a3b` — text, 64k, MTP
- `qwen4-35b-a3b-128k` — text, 128k, q4 KV
- `qwen4-35b-a3b-192k` — text, 192k, q4 KV
- `qwen4-35b-a3b-vision` — vision, projector on GPU, 48k
- `qwen4-35b-a3b-vision-cpu` — vision, projector in RAM, 128k

A request names the model, and the router loads it. With `--models-max 1` and
`--models-memory-margin 256` the previously loaded model is unloaded first. Measured swap:
7–9 s including load; the vision-cpu request that also encoded an image took 34 s.

Trade-off: only one model is resident at a time on 6 GB, so each switch costs ~9 s. If you only
need text, `away.sh` is simpler and never swaps.

So yes: a harness can switch between text and vision by changing the `model` field. Router mode
does not cost speed: it just spawns one child llama-server per model with the preset flags and
proxies to it. Measured 32.3 t/s vs 34.0 t/s single-model; the 2 t/s difference is run-to-run
noise (the same profile measured 33.1–34.0 across runs).

## Using it from Pi

`pi-models.json` has two layers:

1. `providers.llama.cpp.modelOverrides` — used with router mode. Pi's built-in llama.cpp
   provider auto-discovers the models and context length; the overrides fix the thinking
   support, sampling and per-model context. Use `/login llama.cpp` (URL + API key) once.

### Why Pi doesnt have "none" and "medium" thinkings presents; Qwen4 only supports off, low, high and xhigh.

Pi's built-in llama.cpp provider hardcodes this thinking map:

```
{ off: "off", minimal: null, low: null, medium: "medium", high: null, xhigh: null }
```

So only off and medium were selectable. Worse, it uses thinkingFormat `qwen-chat-template`,
which sends only `chat_template_kwargs.enable_thinking = true/false` — it never sends
`reasoning_effort`. Qwen4's template therefore fell back to its default, which is "high".
So "medium" was a label invented by Pi that silently meant "thinking on at high effort".
Qwen4 itself has only off, low, high and xhigh.

The overrides replace that with thinkingFormat `openai` + supportsReasoningEffort, so Pi sends
real `reasoning_effort` values, and set minimal/medium to null so the fake levels disappear.
Verified by composing Pi's provider with the override:

- levels shown by `/thinking`: `["off", "low", "high", "xhigh"]`
- off → `reasoning_effort=none`, non-thinking sampling (temp 0.7, top_p 0.8, pp 1.5)
- low → `reasoning_effort=low`, thinking_budget_tokens 2048
- high → `reasoning_effort=high`, thinking_budget_tokens 15360
- xhigh → `reasoning_effort=xhigh`, thinking_budget_tokens 15360

After copying `pi-models.json` to the other machine, restart Pi (or open `/model` to reload). Pi 1.8.0
is what is installed here now; the override format is the same as 1.5.0.

**Pi setup on the other machines:**

Copy `pi-models.json` to `~/.pi/agent/models.json` (or merge the providers). Then
run `/login llama.cpp` once with the URL and API key when using away-router.sh. `/thinking`
offers exactly the levels Qwen4 has:

- off — `reasoning_effort=none`, non-thinking sampling (temp 0.7, pp 1.5)
- low — `reasoning_effort=low`, 2048 token cap
- high — `reasoning_effort=high`, 15360 token cap
- xhigh — `reasoning_effort=xhigh`, 15360 token cap

There is no "minimal" or "medium": they are set to null in the config, so Pi hides them. If you
map a level to "minimal" or "max" by hand, llama.cpp rejects it with HTTP 400.

## Thinking / sampling

- Thinking mode: temp 1.0, top_p 0.95, top_k 20, min_p 0.0
- Non-thinking mode: temp 0.7, top_p 0.80, top_k 20, min_p 0.0, presence_penalty 1.5

The server defaults to thinking. To turn it off per request, send
`"chat_template_kwargs":{"enable_thinking":false}` AND the non-thinking sampling above, or
the model rambles (that was the "chokes when thinking is off" bug). Sending only
`"reasoning_effort":"off"` returns HTTP 500 from the template.
pi-models.json applies both sampling sets automatically per thinking level.

## Stability near the context limit

`--no-context-shift` is on, so old tokens are never silently dropped. Keep chats under 70–80%
of the window. `-np 1` avoids slot confusion. Prompt-cache reuse across agent turns is 99.8%
with default checkpoints, so long system prompts stay cached.

## Other harnesses (openclaw, Cline, Aider, opencode, ...)

Anything that speaks the OpenAI Chat Completions API works: base URL
`http://<tailscale-ip>:12345/v1`, API key from api-key.txt, model id `qwen4-35b-a3b` (or one of
the router ids). This machine already runs tool calls well in Pi and opencode.

Practical settings for autonomous agents:

- thinking level low (not off) for multi-step tool loops; off for one-shot answers
- keep the chat under 70–80% of the context window, or use the 192k/256k profiles
- set a request timeout around 10 minutes; long prefills at 128k+ are slow
- give the agent a scratch directory, not your home
- use `--api-key` and Tailscale only; never expose port 12345 to the internet

## Image requests

Works with vision.sh, vision-cpu.sh and the router's vision models. Python example:

```python
import base64, json, urllib.request
b64 = base64.b64encode(open("shot.png","rb").read()).decode()
body = {"model":"qwen4-35b-a3b-vision-cpu",
        "messages":[{"role":"user","content":[
    {"type":"text","text":"What is wrong in this screenshot?"},
    {"type":"image_url","image_url":{"url":"data:image/png;base64,"+b64}}]}],
    "max_tokens":300,
    "chat_template_kwargs":{"enable_thinking":False}}
req = urllib.request.Request("http://<tailscale-ip>:12345/v1/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Content-Type":"application/json","Authorization":"Bearer "+open("api-key.txt").read().strip()})
print(json.load(urllib.request.urlopen(req))["choices"][0]["message"]["content"])
```

## The engram

`per_layer_token_embd.weight` is a 20.5B-value n-gram table that lives in the second model
file. `-ot per_layer_token_embd=CPU` plus lazy mode keeps it in host RAM and streams rows from
the SSD. It never uses VRAM, so it cannot be used to lower VRAM further.

## notes on files

- **away-router.sh** is the "cashier" for the harness you use — it lists models/configurations,
  unloads the current config and loads the newly selected one (e.g. 64k → 128k). Tested with the
  Pi harness, worked nicely.
- **_lib.sh** helps when disconnecting from the terminal — it can be launched via SSH and run in
  background without having an SSH tunnel open to keep the Qwen4 server alive.
