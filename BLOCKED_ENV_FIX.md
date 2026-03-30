# Fix: "Blocked skill env overrides for smartsaas: SMARTSAAS_API_KEY"

OpenClaw blocks passing the **skill’s** `env` (e.g. `skills.entries.smartsaas.env`) into the shell when it runs scripts. The scripts still need `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` in the environment.

Per [OpenClaw Environment Variables](https://docs.openclaw.ai/help/environment), OpenClaw loads env from (among others):

1. **Process environment** (what the Gateway already has)
2. **`.env` in the current working directory**
3. **Global `.env` at `~/.openclaw/.env`** (does not override)
4. **Config `env` block** in `~/.openclaw/openclaw.json` (applied only if missing)

So use one of the methods below so the vars are in the **process** (or in a loaded `.env`), not only in the skill block.

---

## Recommended: `~/.openclaw/.env` (per OpenClaw docs)

OpenClaw loads **`~/.openclaw/.env`** into the process. Add the SmartSaaS vars there so the gateway (and any scripts it runs) have them:

```bash
# Create or edit ~/.openclaw/.env (use your real base URL and API key from SmartSaaS APIScreen)
echo 'SMARTSAAS_BASE_URL=https://your-smartsaas-api.example.com' >> ~/.openclaw/.env
echo 'SMARTSAAS_API_KEY=your-api-key-from-smartsaas-apiscreen' >> ~/.openclaw/.env
```

Or create `~/.openclaw/.env` with (replace with your values):

```
SMARTSAAS_BASE_URL=https://your-smartsaas-api.example.com
SMARTSAAS_API_KEY=your-api-key-from-smartsaas-apiscreen
```

**Restart OpenClaw** after adding the file. The "Blocked skill env overrides" message may still appear in logs, but the scripts will get the vars from the process environment (loaded from `.env`).

---

## Alternative: top-level `env` in openclaw.json

The config **`env`** block in `~/.openclaw/openclaw.json` is applied for missing keys. Add a top-level `env` (not under `skills`):

```json
{
  "env": {
    "SMARTSAAS_BASE_URL": "https://your-smartsaas-api.example.com",
    "SMARTSAAS_API_KEY": "your-api-key-from-smartsaas-apiscreen"
  },
  ...
}
```

See [Environment Variables](https://docs.openclaw.ai/help/environment) for precedence and syntax.

---

## Alternative: wrapper script or shell export

- **Wrapper script:** Run OpenClaw via `./run-openclaw-with-env.sh` from this repo (it exports the vars then runs `ollama launch openclaw --config`).
- **Same terminal:** Before starting OpenClaw, run `export SMARTSAAS_BASE_URL=...` and `export SMARTSAAS_API_KEY=...`, then start OpenClaw.

---

**Note:** The "compaction-safeguard" warnings in the logs are unrelated — they’re about conversation compaction, not the SmartSaaS skill or env.
