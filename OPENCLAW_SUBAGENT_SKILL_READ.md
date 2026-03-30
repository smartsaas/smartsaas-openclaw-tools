# Why the agent cannot read the skill file (root cause + fix)

The messages you see (“I'll proceed by reading the file … SKILL.md”, “error accessing the file”) come from the **main agent**. The same blocked-read can also affect a sub-agent if one is used.

## What’s happening

1. You ask to create a dataset (and add items).
2. OpenClaw selects the **smartsaas** skill and tells the **main agent** (in the system prompt) to use the skill at:
   **`/opt/homebrew/lib/node_modules/openclaw/skills/smartsaas/SKILL.md`**
3. The prompt says: *"If exactly one skill clearly applies: read its SKILL.md at \<location\> with \<readTool\>, then follow it."*
4. So the **main agent** tries to **read** that path.
5. The **read tool** (or sandbox) **blocks** that path (e.g. only workspace paths allowed).
6. Read fails → the agent has no steps → it reports “error accessing the file” or “let’s try another approach”.

So the agent is not “refusing” to read the file. The **runtime blocks** reading that path. The path is chosen by OpenClaw when it builds the skill list (from the installed package dir), and that path is outside what the read tool allows.

## Root cause (in OpenClaw)

- The **skill location** passed to the agent is the **resolved path** where the skill was loaded (e.g. `node_modules/openclaw/skills/smartsaas/SKILL.md`).
- The **read tool** only allows certain paths (e.g. workspace), so **node_modules is not readable**.
- So: **prompt says “read SKILL.md at \<node_modules path\>”** → **read is disallowed** → the (main) agent cannot get the steps.

Fixing this has to happen **inside OpenClaw**, not in this repo.

## Fixes OpenClaw could implement

1. **Allow read from skill paths**  
   When building the sub-agent (or its sandbox), add the resolved skill directory (or SKILL.md path) to the **read-tool allowlist** so the sub-agent can read that file.

2. **Prefer workspace skill path when possible**  
   If the same skill is available from **extraDirs** and that dir is under the **current workspace**, use the **workspace-relative path** (e.g. `skills/smartsaas/SKILL.md`) in \<location\> instead of the node_modules path. Then the existing read allowlist (workspace) would already allow it.

3. **Inject SKILL content for sub-agent tasks**  
   When creating a sub-agent task for a skill, **read SKILL.md on the server** and **inject its content** into the task prompt (or context) so the sub-agent does **not** need to call the read tool at all. Then the path allowlist is irrelevant.

Any one of these would fix the “error accessing the file” / time-out behavior.

## What you can do now (workarounds)

- **Tell the main agent to use the workspace file (recommended)**  
  Open **this repo** (smartsaas-openclaw-tools) as the workspace. Then say something like:  
  **“Create the dataset and add items. Follow skills/smartsaas/SKILL.md (run the scripts with execute_shell from workspace root).”**  
  The main agent can read files in the workspace, so it can read **skills/smartsaas/SKILL.md** and run the script commands from there.

- **Report the issue to OpenClaw**  
  Share this file (or the summary above) with the OpenClaw maintainers and ask for one of:  
  - allowlist for skill paths in the read tool (so the agent can read the node_modules path), or  
  - prefer workspace/extraDir path for \<location\> when the skill is under workspace (so \<location\> is e.g. `skills/smartsaas/SKILL.md`), or  
  - inject SKILL.md content into the prompt so the agent does not need to read any file.

## Summary

- **What’s wrong:** The **main agent** is told to read SKILL.md at a **node_modules** path; the read tool **blocks** that path → “error accessing the file”.
- **Where to fix it:** In **OpenClaw** (read allowlist, or prefer workspace path for \<location\>, or inject skill content).
- **Workaround:** Open this repo as workspace and tell the main agent: **“Do not read the skill at node_modules; read skills/smartsaas/SKILL.md from the workspace and follow the dataset+items flow in the skill.”**
