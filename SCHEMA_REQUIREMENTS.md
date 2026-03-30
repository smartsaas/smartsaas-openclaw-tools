# SmartSaaS API – MongoDB shape requirements

Expected document shapes for protected API requests. All shapes are defined in **smartsaas-backend/src/schema/**; this file and `skills/smartsaas/schemas/*.json` mirror them so OpenClaw payloads align with backend validation.

**Source of truth:** `smartsaas-backend/src/schema/` (e.g. Projects.mjs, Data.mjs). When backend schemas change, update `skills/smartsaas/schemas/` and scripts to match.

**Skill chain:** Before creating or posting, run **`scripts/get-schema.sh <resource>`** to retrieve the expected shape.

---

## 1. Data folders (datasets)

**Endpoint:** `POST /api/protected/data/folders`  
**Schema:** `DataSchema/Data.mjs` (UserDataSchema, model `user_datas`)

**Response shape:** `{ "success": true, "message": "Data posted", "data": { "_id": "...", "dataTitle": "...", "userId": "...", ... }, "_id": "<string ObjectId for folderId>" }`. The client uses the **top-level `_id`** as `folderId` when calling `POST .../folders/:folderId/items` to add items.

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| dataTitle | String | ✓ | Name of the dataset |
| dataSchema | Object | If adding content | Schema for items; required for `POST .../folders/:id/items` |
| dataTags | Array | | default [] |
| dataType | String | | |
| description | String | | |
| dataLocation | Object | | |
| departments | Array | | |
| companyId | ObjectId | | |
| shared | Boolean | | default true |
| permissions | Object | | |
| public | Boolean | | default false |
| profileCapture | Boolean | | default false |
| reveal | Object | | { request, response } |
| parentId | ObjectId | | If API supports nesting |

userId, createdBy: set by backend from API key.

---

## 2. Data folder items (content in a dataset)

**Endpoint:** `POST /api/protected/data/folders/:folderId/items`  
**Schema:** `DataSchema/DataContent.mjs` (DataItemSchema, model `data_items`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| data | Object | ✓ | Must match the folder’s dataSchema |
| dataId | ObjectId | ✓ | Set by route from folderId |
| posted_by | ObjectId | ✓ | Set by backend |
| flagged | Boolean | | default false |
| priority | Number | | default 0 |
| location | Object | | |
| images | Array | | default [] |
| companyId | ObjectId | | |
| aiNotes | String | | |

If the folder has no dataSchema, the backend should reject with 400.

---

## 3. Projects

**Endpoint:** `POST /api/protected/projects`  
**Schema:** `Projects.mjs` (ProjectSchema, model `projects`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| title | String | ✓ | |
| description | String | ✓ | |
| status | String | ✓ | enum: active, inactive, completed, archived; default active |
| start_date | Date | ✓ | |
| end_date | Date | | |
| tags | Array | | |
| userId | ObjectId | | |
| companyId | ObjectId | | |
| dateRange | String | | |
| team | Array | | ObjectIds ref user_stores |
| createdBy, owner | ObjectId | | Set by backend |

---

## 4. Work packages

**Endpoint:** `POST /api/protected/projects/:projectId/work-packages`  
**Schema:** `Projects.mjs` (WorkPackageSchema, model `work_package`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| work_package_title | String | | |
| description | String | | |
| start_date | Date | ✓ | |
| end_date | Date | | |
| dateRange | Object | | |
| task_list | Array | | TaskSchema[]; default [] |
| team | Array | | default [] |
| index | Number | | |
| completed | Boolean | | default false |
| createdBy | ObjectId | ✓ | Set by backend |

---

## 5. Tasks

**Endpoint:** `POST /api/protected/projects/:projectId/work-packages/:workPackageId/tasks`  
**Schema:** `Projects.mjs` (TaskSchema, model `task`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| task_title | String | ✓ | |
| description | String | ✓ | |
| related_product | String | | |
| assigned_to | Array | | ObjectIds ref user_stores |
| completed | Boolean | | default false |
| flagged | Boolean | | default false |
| status | String | | |
| start_date | Date | | |
| end_date | Date | | |
| date_range | Object | | |
| can_fail | Boolean | | default false |
| notes | Array | | |
| createdBy | ObjectId | ✓ | Set by backend |
| access_list | Array | | |

---

## 6. Campaigns

**Endpoint:** `POST /api/protected/sales/create-campaign`  
**Schema:** `SalesSchemas/Campaign.mjs` (CampaignSchema, model `campaigns`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| campaign_title | String | | |
| createdBy | ObjectId | ✓ | Set by backend |
| status | String | | enum: active, in-progress, inactive, completed, draft, pending; default inactive |
| department | String | | |
| start_date | Date | | |
| end_date | Date | | |
| creative_concept | String | | |
| target_audience | Array | | ObjectIds ref user_datas |
| goals | String | | |
| bounce_list | Array | | default [] |
| financial_projection | String | | |
| sales_target | Number | | |
| budget | Number | | |
| figures | Object | | total_revenue, total_cost, etc. |
| tracker | Object | | default {} |
| team | Array | | ObjectIds ref user_stores |
| marketing_channels | marketing_scope | String | |
| description | coordinator | String | |
| tags | Array | | |
| stages | Array | | StageSchema[]; each: title, description, owner, category, when, headline, stage_action (ref templates) |
| funnel_audience_data | Array | | default [] |
| ownerId | ObjectId | | |

---

## 7. Email templates

**Endpoint:** `POST /api/protected/templates/post-email-template`  
**Schema:** `TemplateModels/Email.mjs` (EmailTemplateSchema, model `email_templates`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| title | String | ✓ | |
| content | Object | | |
| projectData | Object | | |
| description | String | | |
| tags | Array | | |
| parent | ObjectId | | ref email_templates |
| snapShot | String | | |
| createdBy | ObjectId | | Set by backend |
| companyId | ObjectId | | |
| global | Boolean | | default false |
| standardTemplateType | String | | enum: project, calendar, invitation |
| dynamicText | Array | | default [] |

---

## 8. Webpage templates

**Endpoint:** `POST /api/protected/templates/webpages/post-template`  
**Schema:** `TemplateModels/Webpage.mjs` (WebpageTemplateSchema, model `webpage_templates`)

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| title | String | ✓ | |
| description | String | | |
| content | Object | | e.g. { html: '...' } |
| tags | Array | | default [] |
| companyId | ObjectId | | |
| createdBy | ObjectId | | Set by backend |
| isPublished | Boolean | | default false |
| urlSlug | String | | unique, sparse |
| snapShot | String | | |
| global | Boolean | | default false |

---

## 9. Integrations (catalog)

**Schema:** `IntegrationSchema/Integration.mjs` (model `Integration`).  
Used for integration definitions; user-connected integrations may use different storage. List/remove/sync scripts use protected endpoints that may reference this shape.

| Field | Type | Notes |
|-------|------|-------|
| title | String | required, unique |
| description | String | required |
| price | Number | default 0 |
| global | Boolean | default false |
| meta | String | |
| status | String | enum: active, inactive, draft |
| auth, endPoints, webhooks | Object/Map | |

---

## Summary for the agent (OpenClaw)

- **Datasets:** Use `Data.mjs`: dataTitle (required), dataSchema when content will be added. create-dataset.sh accepts dataTitle, parentId, or full bodyJson.
- **Data items:** Use `DataContent.mjs`: body is the item’s `data` (must match folder’s dataSchema). add-to-dataset.sh: folderId, jsonBody.
- **Projects:** Use `Projects.mjs`: title, description, status, start_date (required). create-project.sh may send name/description; API may map name → title.
- **Work packages:** work_package_title, description, start_date (required). create-work-package.sh may send name/description.
- **Tasks:** task_title, description (required). create-task.sh may send title/description; API may map title → task_title.
- **Campaigns:** Use `SalesSchemas/Campaign.mjs`: campaign_title, createdBy, stages, status, etc. create-campaign.sh takes campaign JSON.
- **Email templates:** Use `TemplateModels/Email.mjs`: title (required), content, description, tags. create-email-template.sh takes JSON.
- **Webpage templates:** Use `TemplateModels/Webpage.mjs`: title (required), description, content, urlSlug, isPublished. create-webpage-template.sh takes JSON.
- Always send shapes that match the backend schemas above; backend returns 400 when validation fails.
