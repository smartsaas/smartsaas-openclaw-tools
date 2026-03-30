# Troubleshooting

## How to check permissions

**1. File permissions (can the agent run the scripts?)**

From a terminal, run (use your actual repo path):

```bash
# Repo and scripts path
REPO="/Users/sarfrazhussain/smartsaas-openclaw-tools"
ls -la "$REPO/skills/smartsaas/scripts/create-dataset.sh"
```

- The script should be **executable** (`-rwxr-xr-x` or similar). If not: `chmod +x "$REPO/skills/smartsaas/scripts/"*.sh`
- Every directory in the path (`$REPO`, `skills`, `smartsaas`, `scripts`) must be **traversable** by the user that runs OpenClaw/execute_shell (e.g. `chmod o+rx` on each if the runner is a different user).

**2. OpenClaw skill env (are URL and key passed to scripts?)**

- Check OpenClaw logs when a script runs. If you see **"Blocked skill env overrides for smartsaas: SMARTSAAS_API_KEY"** (or SMARTSAAS_BASE_URL), the process is **not** passing those vars to the shell — scripts will fail with "must be set".
- **Fix:** Set `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` in the **system environment** before starting OpenClaw (e.g. `export` in the same shell, or in the process that launches the gateway), or enable any OpenClaw allowlist for this skill’s env.

**3. API key permissions (does the key have access in SmartSaaS?)**

- In SmartSaaS, open **APIScreen** (or where you created the key) and check the key’s **scopes/permissions**. For datasets you need at least `data:read` and `data:write`. For knowledge/research use `knowledge:read` / `knowledge:write`.
- Test the key manually (same base URL as in env):
  ```bash
  curl -sk -X GET "$SMARTSAAS_BASE_URL/api/protected/data/folders" \
    -H "Authorization: Bearer $SMARTSAAS_API_KEY"
  ```
  A 200 with JSON means the key and URL are valid; 401/403 means key or permissions are wrong.

---

## "Skipping skill path that resolves outside its configured root" / Skill not loading

**If the agent never follows the skill (suggests clawhub, runs pwd, ignores SKILL.md):** OpenClaw is not loading the skill because the skill path is **outside** the workspace root. **Fix:** From this repo run **`./install-skill-to-workspace.sh`**, set `extraDirs` to the path it prints (e.g. `~/.openclaw/workspace/skills`), restart OpenClaw. See README **"Skill not loading?"** section.

If OpenClaw logs show **"Skipping skill path that resolves outside its configured root"** (under `skills` / warn):

- **Cause:** OpenClaw only loads skills whose path, when **resolved** (e.g. realpath), stays inside a configured root (e.g. workspace root or a specific skill root). If your `extraDirs` entry points at a path that resolves **outside** that root — for example a symlink that points outside the workspace, or an absolute path to another drive/folder that isn’t in the allowed list — OpenClaw skips it and the smartsaas skill is not loaded.
- **Fix 1 (open this repo as workspace):** Start OpenClaw with the **smartsaas-openclaw-tools** repo as the **workspace** (the project/folder you open). Then the configured root usually is this repo, and `extraDirs` pointing to `.../smartsaas-openclaw-tools/skills` should resolve inside that root and not be skipped.
- **Fix 2 (use real path, no symlink):** In `openclaw.json`, set `skills.load.extraDirs` to the **real absolute path** to this repo’s `skills` folder (e.g. `/Users/sarfrazhussain/smartsaas-openclaw-tools/skills`). Avoid using a symlink that points from inside the “root” to this repo if that makes the resolved path fall outside the root.
- **Fix 3 (copy skill into workspace):** If OpenClaw’s root is fixed to another project, **copy** (don’t symlink) the `skills/smartsaas` folder into that project’s `skills/` directory and point `extraDirs` at that project’s `skills` folder so the skill path resolves inside the root.

---

## "Agent ID not allowed for spawning sub-agents" / Script execution blocked

If the agent reports that **"the smartsaas agent ID is still not allowed for spawning sub-agents"** (or that script execution / execute_shell is not available), and then tries web_fetch for "documentation" or **creates local files or directories** instead of running the scripts:

- **Cause:** OpenClaw is configured to block this skill (or agent) from running shell commands (execute_shell) or from spawning sub-agents. The SmartSaaS skill **requires** execute_shell to run create-dataset.sh and add-to-dataset.sh — there is no alternative that creates datasets in SmartSaaS without running those scripts.
- **Do not:** Use web_fetch to look for "smartsaas skill documentation" (there is no public URL). Do not create a local directory or JSON file and call it "the dataset" — that does not call the SmartSaaS API.
- **Fix:** In OpenClaw configuration, **allow the smartsaas skill (or the current agent) to run execute_shell** or to spawn sub-agents. Check OpenClaw docs and config (e.g. `openclaw.json`, skill permissions, or gateway settings) for options such as:
  - Enabling script execution for skills
  - Allowing the smartsaas skill/agent to spawn sub-agents
  - An allowlist for which skills can run shell commands
  If you cannot change that setting, the only way to create datasets is to run the scripts **manually** in a terminal (see README for env vars and script paths).

---

## Agent says "scripts not present", runs "clawhub install smartsaas", or "use the API directly"

If the agent concludes the SmartSaaS scripts are missing and then suggests `clawhub install smartsaas` or falls back to curl / "use the API directly" (e.g. api.smartsaas.co.uk or api.smartsaas.com):

- **Cause:** The skill is installed by adding this repo's `skills` folder to `extraDirs` in ~/.openclaw/openclaw.json. If that isn't done or OpenClaw wasn't restarted, the agent may not have the skill. If the skill is loaded but the shell cwd isn't this repo, relative paths fail and the agent may assume the skill isn't installed.
- **Fix:** Follow **Installation** in [README.md](README.md): set `extraDirs` to this repo's `skills` folder, set env (SMARTSAAS_BASE_URL, SMARTSAAS_API_KEY), restart OpenClaw, and open this repo as workspace or use full script paths. Do not suggest clawhub install to fix "skill not found"; use full path to scripts.

---

## Sub-agent not receiving env vars (script fails or agent uses placeholder URL/key)

If the script exits with "must be set", or the agent runs it with **placeholder values** like `SMARTSAAS_BASE_URL=https://your-smartsaas-url.com SMARTSAAS_API_KEY=your-api-key` (leading to HTTP 000 or connection failure):

- **Cause:** The **sub-agent** (or the shell that runs the script) does not inherit the skill's env from OpenClaw. Skill env in `openclaw.json` may be passed only to the main agent, or blocked entirely.
- **Do not:** Run the script with fake URL/key in the command. The script must get real values from the **process environment**.
- **Fix:** Set the vars so the **process** that runs OpenClaw has them, so any child process (sub-agent shell) inherits them:
  1. **`~/.openclaw/.env`** — Create this file with `SMARTSAAS_BASE_URL=<your-api-base>` and `SMARTSAAS_API_KEY=<your-key>`. OpenClaw loads it; restart OpenClaw. See [BLOCKED_ENV_FIX.md](BLOCKED_ENV_FIX.md).
  2. **Export before starting OpenClaw:** In the same terminal, `export SMARTSAAS_BASE_URL=... SMARTSAAS_API_KEY=...`, then start OpenClaw (e.g. `ollama launch openclaw --config`).
  3. **Wrapper script:** Run OpenClaw via `./run-openclaw-with-env.sh` from this repo so the vars are in the environment before the gateway starts.

---

## "Blocked skill env overrides for smartsaas: SMARTSAAS_API_KEY" (logs)

If OpenClaw logs show that skill env overrides for `smartsaas` (e.g. `SMARTSAAS_API_KEY`) are **blocked**:

- **Cause:** The gateway may block passing secrets from skill config into the environment when running skill scripts, so `SMARTSAAS_API_KEY` (and possibly `SMARTSAAS_BASE_URL`) never reach the scripts. The scripts then exit with "SMARTSAAS_API_KEY must be set".
- **Fix 1 (system env):** Set the variables in the **system environment** for the process that runs OpenClaw (e.g. in your shell profile, or in the command that starts the gateway), so they are not "skill overrides" and are not blocked:
  ```bash
  export SMARTSAAS_BASE_URL="<your-api-base>"
  export SMARTSAAS_API_KEY="<your-api-key>"
  # then start OpenClaw
  ```
- **Fix 2 (allowlist):** If OpenClaw has a config option to **allow** specific skill env vars (e.g. an allowlist for `smartsaas` or for keys like `SMARTSAAS_*`), enable it so the smartsaas skill receives `SMARTSAAS_API_KEY` and `SMARTSAAS_BASE_URL` when its scripts run. Check OpenClaw docs or config (e.g. `skills.entries.smartsaas.allowEnv` or a global allowlist).

---

## "Error accessing .../node_modules/openclaw/skills/smartsaas/SKILL.md" (sub-agent)

If the sub-agent says it cannot access the file at a path like `/opt/homebrew/lib/node_modules/openclaw/skills/smartsaas/SKILL.md` (or similar under `node_modules/openclaw/skills/`):

- **Cause:** The sub-agent is resolving the smartsaas skill to the **OpenClaw package directory** (where OpenClaw is installed), not to your repo. Your skill lives in this repo (e.g. `smartsaas-openclaw-tools/skills/smartsaas/`), and `extraDirs` in openclaw.json is supposed to point OpenClaw at that folder — but when the sub-agent looks for SKILL.md it may still use the package path.
- **Fix 1:** Copy or symlink this repo’s `skills/smartsaas` folder into OpenClaw’s skills directory so the sub-agent finds it there:
  ```bash
  # Find OpenClaw’s skills path (adjust if your openclaw is installed elsewhere)
  OPENCLAW_SKILLS="/opt/homebrew/lib/node_modules/openclaw/skills"
  # Or: npm root -g then add /openclaw/skills, or on Linux: /usr/local/lib/node_modules/openclaw/skills

  # Copy the skill into that directory (replace with your repo path)
  cp -r /Users/sarfrazhussain/smartsaas-openclaw-tools/skills/smartsaas "$OPENCLAW_SKILLS/"

  # Or symlink so updates in the repo are used automatically
  ln -sfn /Users/sarfrazhussain/smartsaas-openclaw-tools/skills/smartsaas "$OPENCLAW_SKILLS/smartsaas"
  ```
  After that, `.../openclaw/skills/smartsaas/SKILL.md` will exist and the sub-agent can read it.
- **Fix 2:** If OpenClaw has an option to “prefer extraDirs” or to pass the skill path from extraDirs to sub-agents, enable it so the sub-agent reads from your repo path instead of node_modules. Check OpenClaw docs or config for skill path resolution.
- **Fix 3 (workspace fallback):** The runtime may block reading the node_modules path. Open this repo as workspace and ensure the skill is loaded from extraDirs so the agent can read `skills/smartsaas/SKILL.md` from the workspace. The skill contains the dataset+items flow and explicit "do not" rules.

---

## Agent invents scripts (create_dataset.sh, add_investors.sh) or loops without running real scripts

If the agent invents its own `create_dataset.sh` / `add_investors.sh` (with api.smartsaas.co.uk and /datasets) and runs `sh ./create_dataset.sh` (which does not exist), or keeps describing steps without actually calling execute_shell with the exact script paths:

- **Cause:** The agent is not following the skill: it must run the **existing** scripts at `./skills/smartsaas/scripts/create-dataset.sh` and `./skills/smartsaas/scripts/add-to-dataset.sh`, not create new scripts or use api.smartsaas.co.uk.
- **Fix:** The skill (SKILL.md) states: do NOT create or run create_dataset.sh/add_investors.sh; do NOT use api.smartsaas.co.uk or /datasets; run from workspace root and use the flow and command pattern in the "Creating a dataset and adding items" / "Example: dataset + items" section. Tell the agent: *"Follow the SmartSaaS skill (SKILL.md) exactly. Run the existing scripts with execute_shell from workspace root (e.g. ./skills/smartsaas/scripts/create-dataset.sh ...). Do not create any new .sh files."*

---

## Agent uses "action" JSON or wrong API (e.g. /datasets, api.smartsaas.co.uk)

If the agent outputs something like `{"action":"create-dataset", "dataset":"Investor-List", "fields":[...]}` or suggests curl to `POST https://api.smartsaas.co.uk/datasets` or `POST /datasets/Investor-List/records`:

- **Cause:** The agent is not following the skill instructions: it must run the **shell scripts** (create-dataset.sh, add-to-dataset.sh), not a generic action payload. The real endpoints are **POST /api/protected/data/folders** and **POST /api/protected/data/folders/:folderId/items** on **SMARTSAAS_BASE_URL** (your configured API base). OpenDataDSL / api.smartsaas.co.uk is a different product.
- **Fix:** Ensure the smartsaas skill is loaded and the agent is instructed to use it. The skill’s SKILL.md contains a "Do NOT" section and an "Creating a dataset and adding items" / "Example: dataset + items" with the script commands. The agent must use execute_shell to run those scripts.

---

## Scripts "not in expected location" or "SmartSaaS scripts directory is not present"

If the agent says the scripts are not available or the SmartSaaS scripts directory is not present, then execute_shell is likely running with a **working directory other than the repo root**. The scripts are at `skills/smartsaas/scripts/` and must be run from the **workspace root** (the directory that contains `skills/`).

- **Fix:** Ensure the OpenClaw workspace is this repo (smartsaas-openclaw-tools) so that the shell starts in the repo root. Or tell the agent: "Run from the workspace root. If the path fails, use: cd \<full path to smartsaas-openclaw-tools\> && ./skills/smartsaas/scripts/create-dataset.sh ..."
- **Do not let the agent fall back** to creating a local JSON file — that does not call the API. The skill (SKILL.md) says to run from workspace root or use the full path, and never create a local JSON file as a substitute for the API.

---

## "Tool not supported" or agent creates a local file instead of using the API

If the agent says something like "the tool isn't supported for the current runtime" or "we'll need to manually create" and then creates a **local JSON file** (e.g. a local .json file) instead of calling the SmartSaaS API:

- **Cause:** Script execution (e.g. `execute_shell` or "run shell command") is disabled or not available in your OpenClaw setup.
- **Fix:** Enable script/shell execution in OpenClaw so the agent can run the scripts in `skills/smartsaas/scripts/`. The skill only works by running those scripts; it cannot create datasets or add data by writing files in the workspace.
- The agent is also instructed not to ask you for the API key (it comes from OpenClaw config). If scripts fail with "SMARTSAAS_API_KEY must be set", add the key to `skills.entries.smartsaas.env` in `~/.openclaw/openclaw.json`.

---

## "Success" but no output

If the agent reports a task completed (e.g. "create dataset hello-world") but you see **(no output)** or no success/error message, try the following.

## 1. Run the script yourself

From a terminal, with your backend running and env set:

```bash
export SMARTSAAS_BASE_URL="<your-api-base>"
export SMARTSAAS_API_KEY="<your-api-key>"
cd /path/to/smartsaas-openclaw-tools/skills/smartsaas
./scripts/create-dataset.sh "hello-world"
```

You should see either:

- **Success:** `Dataset created: hello-world` plus the API response body, or  
- **Failure:** `Failed (HTTP 404): ...` or `Failed (HTTP 401): ...` (or similar) with the error body.

That tells you whether the backend route exists and accepts your key.

## 2. Backend route

The backend must implement:

- `POST /api/protected/data/folders` for creating datasets  
- with header `Authorization: Bearer <apiKey>`  
- and body `{"title":"hello-world"}` (or similar).

If this route is not implemented, the script will return 404 or 401 and print "Failed (HTTP ...)".

## 3. Env when the agent runs

OpenClaw must pass `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` into the environment when it runs the skill scripts (e.g. from `skills.entries.smartsaas.env` in `openclaw.json`).

If those are missing when the agent runs the script, the script prints:

`Error: SMARTSAAS_BASE_URL and SMARTSAAS_API_KEY must be set.`

and exits. Check that your OpenClaw config has `skills.entries.smartsaas.env` with both variables.

## 4. Names with spaces

For a title with spaces (e.g. "hello world"), the agent must pass it as a **single quoted argument**:

- Correct: `./scripts/create-dataset.sh "hello world"`  
- Wrong: `./scripts/create-dataset.sh hello world` (the second word is treated as parentId)

## 5. Script path and working directory

The agent must run the script from the skill directory or use the full path to the script, and the script must be executable (`chmod +x scripts/*.sh`). If the script is not found or not run, the subagent may report "completed" with no output.
