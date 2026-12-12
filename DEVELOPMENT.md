# Development Guide

How to change this repository. For what is deployed, see [README.md](README.md).

## Workflow

1. Create a branch from `main`: `feat/<topic>` or `fix/<topic>`.
2. Edit the Terraform code in the workspace directory that owns the resource (see [Where things go](#where-things-go)).
3. Run `terraform fmt` and `terraform validate` in that directory.
4. Run `terraform plan` in that directory. It runs on Terraform Cloud, so the plan uses the workspace's own credentials.
5. Update the documentation (see [Documentation](#documentation)).
6. Open a pull request. Apply after merging.

When a change spans workspaces, apply in dependency order: `organization/` → `common/` → `ai/`. For example, a new service account must exist in `common/` before `ai/` can look it up.

### Commit messages

Use Conventional Commits with the workspace as the scope, and describe what the change lets something do:

```
feat(common): let common-api keep visited places in the photo bucket
fix(ai): correct the provider region name
```

Scopes: `organization`, `common`, `ai`. Leave the scope out for repository-wide changes such as docs or Renovate.

## Where things go

### Projects

Each project has one role. Put a new resource in the project whose role it matches, not in the project of the app that happens to use it.

| Project | Workspace | Role | Put here | Do not put here |
|---------|-----------|------|----------|-----------------|
| `ureuzy-org-system` | `organization/` | Governance shared by the whole organization | Workload Identity pools, aggregated audit logs and log sinks, billing export (BigQuery), KMS keys for org-level services | Application workloads or application data |
| `ureuzy-common` | `common/` | Runs the applications | Cloud Run jobs and services, Cloud Build / Cloud Deploy / Artifact Registry, Cloud Scheduler, Pub/Sub, app data in GCS, Secret Manager, API keys, monitoring alerts, **every service account** | AI model usage, org-level settings |
| `ureuzy-ai` | `ai/` | Generative AI usage | Vertex AI (Gemini) usage and its settings | Workloads that run code (Cloud Run, builds) or service accounts |
| `ureuzy` | `organization/` (project only) | Firebase | Nothing else is managed in Terraform | |

Organization-level resources that are not in a project (org IAM, org policies, audit log config, the org log sink, billing budgets) go in `organization/`.

Rules that follow from these roles:

- **Code runs in `ureuzy-common`; other projects provide services to it.** When an app needs something in another project, its service account (created in `common/`) gets a role in that project. Grant the role in the workspace that owns the target project, for example `aiplatform.user` on `ureuzy-ai` in `ai/iam.tf`, or `bigquery.dataViewer` on `ureuzy-org-system` in `organization/iam.tf`.
- **Calls to Gemini go to `ureuzy-ai`**, even from apps in `ureuzy-common`. This keeps AI costs and settings, such as the disabled cache, in one place. Other Google APIs (Maps, Places, Routes, YouTube, Drive) are enabled and billed in `ureuzy-common`, the project of the app that calls them.
- **Data stays next to the app that owns it.** App files go in GCS in `ureuzy-common`. Logs and billing data collected from the whole organization go in `ureuzy-org-system`.
- **A new project** needs a clear role that none of the existing projects covers. Create it in `organization/projects.tf`. If it needs resources of its own, add a new workspace directory with the same files as the others (`backend.tf`, `provider.tf`, `versions.tf`, `variables.tf`, `projects.tf`, `README.md`), and add it to the Structure table and the diagram in `README.md`.

### Files

- All application service accounts are created in `common/serviceaccounts.tf`, even when they only need permissions in another project.
- Another workspace grants permissions to these accounts by looking them up with a `data "google_service_account"` block (see `ai/serviceaccounts.tf`, `organization/serviceaccounts.tf`). Do not use `terraform_remote_state`.
- Each file holds one kind of resource (`iam.tf`, `storage.tf`, `cloudrun.tf`, ...). Add to the existing file rather than creating a new one per feature.

## Conventions

### General

- Region: `asia-northeast1`. Use this region unless a resource needs a multi-region location (for example, the photo bucket uses `ASIA`).
- Turn on APIs by adding them to `activate_apis` in the workspace's `projects.tf`. Add `depends_on = [module.project-services]` to resources that fail when the API is still off (for example, API keys).
- Terraform resource names use `snake_case`. GCP resource names use `kebab-case` (`mitene_downloader` → `mitene-downloader`).
- Write comments that explain *why* a setting is what it is, such as a limit, an exception, or a lifecycle rule. Japanese is fine.

### IAM

- Use `*_iam_member` resources only. Do not use `*_iam_binding` or `*_iam_policy`: they replace bindings that other workspaces or the console manage.
- Group the roles for one principal into one resource with `for_each = toset([...])` and a `# For <name> SA Permissions` comment, following `common/iam.tf`.
- Grant the narrowest scope that works: a bucket, secret, or service account rather than the project. Use IAM conditions to limit a role to object prefixes (see `common_api_photos_ai_edits`).
- Do not create service account keys. Terraform Cloud and GitHub Actions authenticate with Workload Identity Federation. Signed URLs use `signBlob` on the account itself.
  - One exception: the `photo-cdn` Cloudflare Worker reads photos with an HMAC key (`google_storage_hmac_key.photo_cdn`), because Cloudflare cannot use Workload Identity Federation. Its account can only read the photo prefixes the app shows (`photo_cdn_photos`). Do not add more keys like it without the owner's approval.
- Give Cloud Run public access (`allUsers` → `roles/run.invoker`) only to services that need it, and set `ingress = "INGRESS_TRAFFIC_INTERNAL_ONLY"` on services that only receive internal traffic.

### Service accounts and secrets

- Add service accounts to the `local.service_accounts` map in `common/serviceaccounts.tf` with a description. Do not create separate `google_service_account` resources.
- Add secrets to `local.secrets` in `common/secrets.tf`. Terraform creates the secret only. Add values in the console, unless Terraform produces the value itself (see `youtube_api_key`).
- Use API keys only when a service account cannot call the API. Restrict every key to the APIs it needs, and browser keys to the referrers that use them.

### Storage

- Which bucket holds what is written in [cloud_functions/STORAGE.md](https://github.com/ureuzy/cloud_functions/blob/main/STORAGE.md): photos, videos and images in `ureuzy-family-photos`, data that must not be lost in `ureuzy-family-data`, and things that can be rebuilt in `ureuzy-cache`. Follow it when adding a prefix or a bucket, and update it in the same change.
- Buckets set `uniform_bucket_level_access = true`, `public_access_prevention = "enforced"` and `force_destroy = false`.
- Add a lifecycle rule for every prefix that holds temporary or old-version data, with a comment saying why the retention period was chosen.

### Cloud Run apps

The source and the Cloud Run definition (`job.yaml` / `service.yaml`) for every app live in [ureuzy/cloud_functions](https://github.com/ureuzy/cloud_functions). Terraform creates the CI/CD around it and imports the Cloud Run resource, ignoring `template` changes. Change runtime settings such as env vars, image, or memory in `cloud_functions`, not here.

To add an app `<name>` in `common/`:

1. `serviceaccounts.tf`: add `<name>` to `local.service_accounts`.
2. `iam.tf`: grant the account its roles.
3. `cloudbuild.tf`: add a `google_cloudbuild_trigger` that copies an existing one and points to `<name>/`.
4. `clouddeploy.tf`: add a `google_clouddeploy_delivery_pipeline` and a `google_clouddeploy_target`.
5. `cloudrun.tf`: after the first deploy creates the resource, add a `google_cloud_run_v2_job` or `google_cloud_run_v2_service` with an `import` block and `lifecycle { ignore_changes = [template[0]] }`.
6. `schedulers.tf`: add a Cloud Scheduler job if the app runs on a schedule. Run it as the app's own service account.
7. Update the Cloud Run table and the diagrams in `common/README.md`.

### Versions

- Terraform and provider versions are pinned in each workspace's `versions.tf` and in `organization/.tool-versions`. Keep all three workspaces on the same versions.
- Renovate opens the version update pull requests. When updating by hand, update every workspace and the Prerequisites section in `README.md`.

## Documentation

Update the documentation in the same pull request as the code:

| What changed | Update |
|--------------|--------|
| Projects, workspaces, org-level settings, or anything that crosses projects (IAM across projects, log routing, billing, Workload Identity) | The Architecture diagram and the Structure table in [README.md](README.md) |
| Resources inside `common/` (Cloud Run apps, schedulers, CI/CD, buckets, Pub/Sub) | The Resources and Cloud Run tables and the Architecture diagrams in [common/README.md](common/README.md) |
| Files or resources in `organization/` or `ai/` | The Resources table in that directory's `README.md` |
| Versions, workflow, or conventions | [README.md](README.md) Prerequisites, this file, and [AGENTS.md](AGENTS.md) |

The Architecture diagram in `README.md` is a draw.io file, [docs/architecture.drawio.svg](docs/architecture.drawio.svg). It is an SVG that GitHub shows as an image, and it also holds the editable diagram.

- Edit it in draw.io (the desktop app, app.diagrams.net, or the VS Code extension "Draw.io Integration") and save it under the same name. Keep the `.drawio.svg` ending, or the file stops being editable.
- Use the icons from draw.io's Google Cloud library (`mxgraph.gcp2`).
- Before pushing, check that it shows correctly, in the GitHub preview or by exporting it:

  ```bash
  drawio -x -f png -o /tmp/architecture.png docs/architecture.drawio.svg
  ```

Keep the root diagram at the project level: one box per project with its main services as icons, and arrows for how projects and outside services reach each other. Draw app-level detail in the workspace README.

The diagrams in `common/README.md` are still Mermaid. Check that they render before pushing, either in the GitHub preview or with:

```bash
npx -y @mermaid-js/mermaid-cli -i diagram.mmd -o diagram.png
```
