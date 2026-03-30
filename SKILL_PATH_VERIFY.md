# Skill path verification (for sub-agent /opt/homebrew/.../smartsaas/SKILL.md)

## Check results (run from your machine)

**Files exist and are valid:**
- `/opt/homebrew/lib/node_modules/openclaw/skills/smartsaas` → symlink to `.../smartsaas-openclaw-tools/skills/smartsaas`
- `/opt/homebrew/lib/node_modules/openclaw/skills/smartsaas/SKILL.md` → exists, readable (644), UTF-8 text

**Permissions along path:**
| Path | Mode | Issue? |
|------|------|--------|
| `/opt/homebrew/lib/node_modules/openclaw` | drwx------ (700) | Only owner can enter; **sub-agent as other user = permission denied** |
| `/opt/homebrew/lib/node_modules/openclaw/skills` | drwx------ (700) | Same |
| `.../skills/smartsaas` (symlink) | lrwxr-xr-x | OK |
| `.../smartsaas/SKILL.md` | -rw-r--r-- | OK |

If the sub-agent runs as a **different user** (e.g. `node`, `openclaw`), it cannot traverse into `openclaw` or `openclaw/skills` because they are 700. That can cause "error accessing the file" even though the file exists.

**Fix (if sub-agent runs as different user):** Make the directories traversable by others so the sub-agent can reach the symlink and file:
```bash
chmod o+rx /opt/homebrew/lib/node_modules/openclaw
chmod o+rx /opt/homebrew/lib/node_modules/openclaw/skills
```

**Alternative:** If the read tool only allows **workspace** paths (e.g. blocks `/opt/...`), open this repo as workspace and load the skill from extraDirs so the agent reads **skills/smartsaas/SKILL.md** from the workspace.
