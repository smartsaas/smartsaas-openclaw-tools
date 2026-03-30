# OpenClaw SmartSaaS Tools

OpenClaw **skill** that lets the agent create and manage SmartSaaS datasets, projects, work packages, tasks, and team via scripts. The agent runs the scripts with `execute_shell`; scripts call the SmartSaaS protected API using an API key from APIScreen.

---

## Skill not loading? (Agent suggests clawhub install / ignores SKILL.md)

**OpenClaw only loads skills whose path is inside its configured root** (usually the **workspace** folder). If you run OpenClaw with workspace **`~/.openclaw/workspace`** (or any folder that is not this repo), then `extraDirs` pointing at this repo is **outside** that root — OpenClaw skips the skill and the agent never sees SKILL.md. So the agent keeps suggesting `clawhub install` and never runs the scripts.

**Fix: put the skill inside your OpenClaw workspace.**

From this repo, run:

```bash
./install-skill-to-workspace.sh
```

That copies the skill into `~/.openclaw/workspace/skills/smartsaas/` and makes scripts executable. Then in `~/.openclaw/openclaw.json` set:

- `skills.load.extraDirs`: **`["/Users/sarfrazhussain/.openclaw/workspace/skills"]`** (use your real home path)
- `skills.entries.smartsaas.env`: `SMARTSAAS_BASE_URL`, `SMARTSAAS_API_KEY`

Restart OpenClaw. The skill path is now inside the workspace root, so OpenClaw will load it and the agent will get SKILL.md.

To use a different target folder (e.g. another workspace): `./install-skill-to-workspace.sh /path/to/workspace/skills`

---

## Installation (load from this repo via extraDirs)

Point OpenClaw at a `skills` folder that is **inside** the folder OpenClaw uses as workspace (see above). Or open **this repo** as the workspace and use this repo's `skills` path in extraDirs.

**Blocked env or sub-agent not getting vars?** Put the vars in **`~/.openclaw/.env`** so the process (and sub-agent shells) have them. Copy `env.example` to `~/.openclaw/.env` or add `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` there, then restart OpenClaw. See [BLOCKED_ENV_FIX.md](BLOCKED_ENV_FIX.md) and [TROUBLESHOOTING.md](TROUBLESHOOTING.md) ("Sub-agent not receiving env vars"). The agent must not run scripts with placeholder URL/key — run the script alone so it uses the process environment.

1. **Have this repo on your machine** (clone or open the `smartsaas-openclaw-tools` repo).
2. **Optional: copy the skill into OpenClaw’s config folder** so the path stays inside OpenClaw’s root (avoids “Skipping skill path that resolves outside its configured root”):
   ```bash
   mkdir -p ~/.openclaw/skills && cp -R path/to/smartsaas-openclaw-tools/skills/smartsaas ~/.openclaw/skills/
   chmod +x ~/.openclaw/skills/smartsaas/scripts/*.sh
   ```
   Then set `extraDirs` to `["/Users/YOUR_USERNAME/.openclaw/skills"]` (use your home path).
3. **Open OpenClaw config** — usually `~/.openclaw/openclaw.json`. Create it if it doesn’t exist (see `openclaw.example.json` in this repo).
4. **Add the skill via extraDirs** and env. Your config must include:
   - `skills.load.extraDirs`: array containing the **absolute path** to this repo’s `skills` folder (e.g. `"/Users/sarfrazhussain/smartsaas-openclaw-tools/skills"`).
   - `skills.entries.smartsaas.enabled`: `true`.
   - `skills.entries.smartsaas.env`: `SMARTSAAS_BASE_URL` (your SmartSaaS API base) and `SMARTSAAS_API_KEY` (your key from SmartSaaS APIScreen).

   Example (set your real base URL and API key from SmartSaaS APIScreen):
   ```json
   {
     "skills": {
       "load": {
         "extraDirs": ["/path/to/smartsaas-openclaw-tools/skills"]
       },
       "entries": {
         "smartsaas": {
           "enabled": true,
           "env": {
             "SMARTSAAS_BASE_URL": "https://your-smartsaas-api.example.com",
             "SMARTSAAS_API_KEY": "your-api-key-from-smartsaas-apiscreen"
           }
         }
       }
     }
   }
   ```
   If you copied the skill in step 2, use `"extraDirs": ["/Users/YOUR_USERNAME/.openclaw/skills"]` instead.
5. **Make scripts executable** (once) — if using the repo path: `chmod +x /path/to/smartsaas-openclaw-tools/skills/smartsaas/scripts/*.sh`. If you used the copy in step 2, the copy command already made them executable.
6. **Restart OpenClaw** (or reload skills if it supports that) so it loads the skill from extraDirs.
7. **Open this repo as the workspace** in your IDE/OpenClaw when you use the skill, so that when the agent runs scripts, the shell’s current directory is the repo root and `./skills/smartsaas/scripts/` works. If you can’t, the agent must use the **full path** to each script (e.g. `/Users/.../smartsaas-openclaw-tools/skills/smartsaas/scripts/create-dataset.sh`).

**If the agent says the scripts are missing or suggests `clawhub install smartsaas` or “use the API directly”:** The usual cause is (a) `extraDirs` in `openclaw.json` does not point to this repo’s `skills` folder, (b) OpenClaw wasn’t restarted after editing config, or (c) the shell cwd is not this repo — open this repo as workspace or use full script paths.

**If logs show "Skipping skill path that resolves outside its configured root":** OpenClaw is skipping the skill because the path in extraDirs resolves outside the allowed root. **Fix:** Open **this repo** (smartsaas-openclaw-tools) as the workspace when you run OpenClaw, or use the real path (no symlink) in extraDirs, or copy `skills/smartsaas` into your workspace. See [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

**If the agent says "smartsaas agent ID is not allowed for spawning sub-agents" or script execution is blocked:** OpenClaw must allow this skill to run execute_shell. The agent must not fall back to web_fetch or creating local files — that does not create datasets in SmartSaaS. See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) section **"Agent ID not allowed for spawning sub-agents"**.

**If the agent says "scripts directory does not exist" or "skills/smartsaas/scripts/ directory does not exist":** The shell that runs the scripts often does **not** start in this repo. So relative paths like `./skills/smartsaas/scripts/` fail. **Fix:** Open **this repo** (smartsaas-openclaw-tools) as the workspace in OpenClaw so the shell’s cwd is the repo root, or have the agent use the **full path** to the scripts (e.g. `/Users/sarfrazhussain/smartsaas-openclaw-tools/skills/smartsaas/scripts/create-dataset.sh` — use your actual repo path). See [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

**If the (main) agent says "error accessing .../node_modules/openclaw/skills/smartsaas/SKILL.md":** The agent is told to read the skill at that path; the read tool blocks it. See **[OPENCLAW_SUBAGENT_SKILL_READ.md](OPENCLAW_SUBAGENT_SKILL_READ.md)** for root cause and OpenClaw fix. **Workaround:** Open this repo as workspace so the skill is loaded from extraDirs; then the agent can read `skills/smartsaas/SKILL.md` from the workspace. Or copy or symlink this repo’s `skills/smartsaas` into that directory (see [TROUBLESHOOTING.md](TROUBLESHOOTING.md)). If it still can’t read that path (e.g. sandbox), have the agent read **skills/smartsaas/SKILL.md** in this repo instead (runtime blocks node_modules path) — the skill has the dataset+items flow and can be read from the workspace.

## Layout (OpenClaw-style)

```
openclaw-tools/
├── SKILLS.md              # Skill menu: list smartsaas so the agent knows it's available
├── README.md
└── skills/
    └── smartsaas/
        ├── SKILL.md       # Skill definition + instructions for the LLM
        ├── schemas/       # JSON schemas per resource (retrieve before posting)
        │   ├── dataset.json, data-item.json, project.json, work-package.json,
        │   ├── task.json, campaign.json, email-template.json, webpage-template.json
        └── scripts/       # Scripts the agent runs via execute_shell
            ├── get-schema.sh   # Run first: get-schema.sh <resource> to get expected POST shape
            ├── create-dataset.sh
            ├── add-to-dataset.sh
            ├── list-datasets.sh
            ├── get-data-content.sh
            ├── list-knowledge.sh
            ├── get-knowledge.sh
            ├── create-knowledge.sh
            ├── post-research.sh
            ├── create-project.sh
            ├── list-projects.sh
            ├── create-work-package.sh
        ├── create-task.sh
        ├── assign-task.sh
        ├── add-team-member.sh
        ├── list-integrations.sh
        ├── remove-integration.sh
        ├── sync-shopify-products.sh
        ├── get-product-sync-status.sh
        ├── pull-products-from-integration.sh
        ├── push-products-to-integration.sh
        ├── get-available-integrations.sh
        ├── refresh-user.sh
        ├── get-data-favourites.sh
        ├── get-project-favourites.sh
        ├── get-user-companies.sh
        ├── get-users.sh
        ├── get-user-hierarchy.sh
        ├── get-calendar-schema.sh
        ├── get-calendar-content.sh
        ├── list-active-campaigns.sh
        ├── create-campaign.sh
        ├── start-campaign.sh
        ├── list-email-templates.sh
        ├── create-email-template.sh
        ├── update-email-template.sh
        ├── send-test-email.sh
        ├── list-webpage-templates.sh
        ├── create-webpage-template.sh
        ├── update-webpage-template.sh
        ├── dispatch-openclaw-webhook.sh
        ├── post-openclaw-event.sh
        └── configure-openclaw-cron.sh
```

## Setup

1. **Create an API key** in SmartSaaS (APIScreen) with the permissions you need:
  - `data:read` / `data:write` — datasets
  - `projects:read` / `projects:write` — projects, work packages, tasks, team
  - `knowledge:read` / `knowledge:write` — knowledge articles, post research
2. **Add this skill to OpenClaw**
  Point OpenClaw at this repo (or copy the `skills/smartsaas` folder into your OpenClaw skills directory). For example in `~/.openclaw/openclaw.json`:
   Or copy `skills/smartsaas` into `~/.openclaw/workspace/skills/` (or your workspace `skills/`).
3. **Ensure SKILLS.md is used**
  If OpenClaw does not auto-generate it from the skill dirs, add an entry for this skill to your SKILLS.md (see repo root `SKILLS.md` for the line to add).
4. **Configure base URL and API key**
  Scripts read `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY`. Set them where OpenClaw runs (e.g. in `skills.entries.smartsaas.env` or system env). **You can change the base URL at any time** (e.g. to test against a local backend).  
  **If logs show "Blocked skill env overrides for smartsaas: SMARTSAAS_API_KEY"**, the gateway is not passing skill env to scripts. Set the variables in the **system environment** before starting OpenClaw, or enable an allowlist for this skill (see [TROUBLESHOOTING.md](TROUBLESHOOTING.md)).
   **Default (local testing):** Base URL is set to local backend. Change to production when done testing.
   **Production:** When done testing, set `SMARTSAAS_BASE_URL` to `https://api.smartsaas.pro`.
   Use an API key from APIScreen that’s valid for that environment. Switch back to the production URL when you’re done testing.
   Do not log or commit the API key.
5. **Make scripts executable** (if needed):
  ```bash
   chmod +x skills/smartsaas/scripts/*.sh
  ```

To verify everything can run: see **[TROUBLESHOOTING.md — How to check permissions](TROUBLESHOOTING.md#how-to-check-permissions)** (file permissions, OpenClaw env, API key scopes).

## Testing locally

Set **SMARTSAAS_BASE_URL** to your SmartSaaS API base (e.g. `https://api.smartsaas.pro` or your local backend). Set **SMARTSAAS_API_KEY** from SmartSaaS APIScreen. Scripts require both; no defaults in production.

All scripts use the same env vars, so switching the URL is enough to point the skill at a different backend.

## Scripts (usage)

### Data & projects


| Script                   | Args                                          | Purpose                      |
| ------------------------ | --------------------------------------------- | ---------------------------- |
| `create-dataset.sh`      | `dataTitle` [parentId] [bodyJson]             | Create a data folder/dataset (shape: Data.mjs; include dataSchema to add content later) |
| `add-to-dataset.sh`      | `folderId` `itemJson`                          | Add item (data per DataContent.mjs; must match folder schema) |
| `get-data-content.sh`   | `folderId` [type]                             | Get dataset content (type: document \| invoice \| omit for items) |
| `list-datasets.sh`       | `[parentId]`                                  | List datasets                |
| `create-project.sh`      | `title` [description]                          | Create a project (shape: Projects.mjs) |
| `list-projects.sh`       | —                                             | List projects                |
| `create-work-package.sh` | `projectId` `work_package_title` [description]  | Create work package (Projects.mjs)     |
| `create-task.sh`         | `projectId` `workPackageId` `task_title` [description] | Create a task (Projects.mjs TaskSchema) |
| `assign-task.sh`         | `projectId taskId [assignedTo]`               | Assign or update task        |
| `add-team-member.sh`     | `projectId userId [role]`                     | Add team member              |


### Integrations (sync with user integrations)


| Script                              | Args                     | Purpose                                      |
| ----------------------------------- | ------------------------ | -------------------------------------------- |
| `list-integrations.sh`              | —                        | List user's connected integrations           |
| `remove-integration.sh`             | `integration`            | Remove an integration (e.g. gmail, shopify)  |
| `sync-shopify-products.sh`          | —                        | Sync products from Shopify                   |
| `get-product-sync-status.sh`        | `dataId`                 | Get product sync status for a data folder    |
| `pull-products-from-integration.sh` | `dataId integrationType` | Pull products from integration into folder   |
| `push-products-to-integration.sh`   | `dataId integrationType` | Push folder products to integration          |
| `get-available-integrations.sh`     | —                        | List available integrations for product sync |


### Core tasks


| Script                      | Args                | Purpose                                           |
| --------------------------- | ------------------- | ------------------------------------------------- |
| `refresh-user.sh`           | —                   | Refresh user session/data                         |
| `get-data-favourites.sh`    | —                   | Get user's data favourites                        |
| `get-project-favourites.sh` | —                   | Get user's project favourites                     |
| `get-user-companies.sh`     | —                   | Get user's companies                              |
| `get-users.sh`              | `[page] [pageSize]` | List users (paginated)                            |
| `get-user-hierarchy.sh`     | —                   | Get user hierarchy                                |
| `get-calendar-schema.sh`    | —                   | Get calendar schema                               |
| `get-calendar-content.sh`   | `date`              | Get calendar content for a date (e.g. 2025-03-15) |


### Knowledge & research

| Script                  | Args                          | Purpose                                                       |
| ----------------------- | ----------------------------- | ------------------------------------------------------------- |
| `list-knowledge.sh`     | `[page] [limit] [sortBy] [sortOrder]` | List knowledge (paginated). Permission: knowledge:read.      |
| `get-knowledge.sh`      | `id`                          | Get one knowledge article by id. Permission: knowledge:read.  |
| `create-knowledge.sh`   | `articleJson`                 | Create knowledge article (title, content, featuredImage, …). Permission: knowledge:write. |
| `post-research.sh`      | `researchJson`                | Post research (saved as knowledge; title, findings/content, source, url). Permission: knowledge:write. |


### Campaigns


| Script                     | Args                    | Purpose                                      |
| -------------------------- | ----------------------- | -------------------------------------------- |
| `list-active-campaigns.sh` | —                       | List active sales campaigns                  |
| `create-campaign.sh`       | `campaignJson` [userId] | Create a campaign (shape: SalesSchemas/Campaign.mjs) |
| `start-campaign.sh`        | `campaignId`            | Start a scheduled campaign                   |


### Email templates


| Script                     | Args                             | Purpose                                               |
| -------------------------- | -------------------------------- | ----------------------------------------------------- |
| `list-email-templates.sh`  | —                                | List email templates                                  |
| `create-email-template.sh` | `templateJson`                   | Create email template (shape: TemplateModels/Email.mjs) |
| `update-email-template.sh` | `payloadJson`                    | Update email template (id + fields)                   |
| `send-test-email.sh`       | `templateId` `toEmail` [subject] | Send test email for a template                        |


### Website (webpage) templates


| Script                       | Args       | Purpose                                                              |
| ---------------------------- | ---------- | -------------------------------------------------------------------- |
| `list-webpage-templates.sh`  | —          | List webpage templates                                               |
| `create-webpage-template.sh` | `templateJson` | Create webpage template (shape: TemplateModels/Webpage.mjs) |
| `update-webpage-template.sh` | `dataJson` | Update webpage template (must include _id)                           |


### Events & webhook (cron, dispatch)


| Script                         | Args                      | Purpose                                                                       |
| ------------------------------ | ------------------------- | ----------------------------------------------------------------------------- |
| `dispatch-openclaw-webhook.sh` | `[jsonPayload]`           | POST to `{base}/api/protected/openclaw/webhook` (optional body; default ping) |
| `post-openclaw-event.sh`       | `eventType` [jsonPayload] | Post event (e.g. cron, daily_sync) to webhook                                 |
| `configure-openclaw-cron.sh`   | `configJson`              | Configure cron/schedule (backend: POST `/api/protected/openclaw/cron`)        |


Webhook endpoint: `{SMARTSAAS_BASE_URL}/api/protected/openclaw/webhook`. Use for cron jobs, scheduled tasks, and event dispatch.

The backend must expose the protected API at `/api/protected/*` and authenticate with `Authorization: Bearer <apiKey>`. All request shapes follow **smartsaas-backend/src/schema/** (Data.mjs, DataContent.mjs, Projects.mjs, etc.). See [SCHEMA_REQUIREMENTS.md](SCHEMA_REQUIREMENTS.md) for field-level requirements.

**Schema chain:** Before any create or POST, the agent can run `scripts/get-schema.sh <resource>` to get the expected shape from `schemas/*.json`. **Dataset + items:** Create the dataset (with dataSchema); the create response has shape `{ "success", "message", "data", "_id" }` — use the **top-level `_id`** as `folderId` in `add-to-dataset.sh` for each item.

If the agent reports success but you see **(no output)**, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md) (run the script manually, check backend route and env).

---

## Will it work in OpenClaw and call APIs on the user’s behalf?

**Yes, once these are in place:**


| Requirement                    | Status / what to do                                                                                                                                                                                                           |
| ------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Skill loaded in OpenClaw**   | Add this repo’s `skills` folder via `skills.load.extraDirs` in `openclaw.json`, or copy `skills/smartsaas` into your OpenClaw workspace `skills/` directory.                                                                  |
| **Skill visible to the agent** | Your SKILLS.md (or OpenClaw’s skill list) must include the `smartsaas` skill so the agent knows it can use it.                                                                                                                |
| **Agent can run scripts**      | The agent must be allowed to use `execute_shell` (or the tool that runs shell commands). Scripts are in `skills/smartsaas/scripts/` and must be run from that directory (or with that path).                                  |
| **Env vars when scripts run**  | Set `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` in the environment where the agent runs (e.g. `skills.entries.smartsaas.env` in `openclaw.json`, or system env). The key is the **user’s** API key from SmartSaaS APIScreen. |
| **Backend protected API**      | The SmartSaaS backend must implement the protected routes (`/api/protected/data/folders`, `/api/protected/projects`, etc.) and accept `Authorization: Bearer <apiKey>`. Without these, scripts will get 404/401.              |


When the user configures **their** API key in OpenClaw, the agent runs the scripts with that key; the backend then attributes all requests to that user. So the agent **does** call the APIs on the user’s behalf, scoped to that user’s key and permissions.