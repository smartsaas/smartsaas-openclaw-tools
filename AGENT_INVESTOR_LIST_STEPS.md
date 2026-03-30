# Create Investor-List dataset and add London investors (agent steps)

Use this file when the sub-agent cannot read `.../openclaw/skills/smartsaas/SKILL.md`. Run these steps yourself with **execute_shell**; do not ask for an API key or output curl for the user.

## 1. Create the dataset

Run (from repo root or from `skills/smartsaas`; scripts need `SMARTSAAS_BASE_URL` and `SMARTSAAS_API_KEY` in env):

```bash
./skills/smartsaas/scripts/create-dataset.sh "Investor-List" "" '{"dataTitle":"Investor-List","dataSchema":{"fields":[{"name":"Name","type":"string"},{"name":"Email","type":"string"},{"name":"Phone","type":"string"},{"name":"City","type":"string"},{"name":"Country","type":"string"}]}}'
```

Or if your shell is already in `skills/smartsaas`:

```bash
./scripts/create-dataset.sh "Investor-List" "" '{"dataTitle":"Investor-List","dataSchema":{"fields":[{"name":"Name","type":"string"},{"name":"Email","type":"string"},{"name":"Phone","type":"string"},{"name":"City","type":"string"},{"name":"Country","type":"string"}]}}'
```

## 2. Get the dataset id from the response

The script prints JSON. Find the **top-level `_id`** in the response (e.g. `{"success":true,"message":"Data posted","data":{...},"_id":"507f1f77bcf86cd799439011"}`). That value is the **folderId** for step 3.

## 3. Add each investor

Run **add-to-dataset.sh** once per investor. Replace `FOLDER_ID` with the `_id` from step 2.

First investor:

```bash
./skills/smartsaas/scripts/add-to-dataset.sh FOLDER_ID '{"Name":"John Doe","Email":"john.doe@example.com","Phone":"+44 7911 123456","City":"London","Country":"United Kingdom"}'
```

Second investor:

```bash
./skills/smartsaas/scripts/add-to-dataset.sh FOLDER_ID '{"Name":"Jane Smith","Email":"jane.smith@example.com","Phone":"+44 7722 234567","City":"London","Country":"United Kingdom"}'
```

## Notes

- API key is in OpenClaw config; do not ask the user for it. If the script says "SMARTSAAS_API_KEY must be set", tell the user to add it to `~/.openclaw/openclaw.json` under `skills.entries.smartsaas.env`.
- Endpoints are **POST /api/protected/data/folders** and **POST /api/protected/data/folders/:folderId/items** on SMARTSAAS_BASE_URL (your configured API base). Not /datasets or api.smartsaas.co.uk.
- Run these commands with execute_shell; do not output "steps for the user" or curl examples.
