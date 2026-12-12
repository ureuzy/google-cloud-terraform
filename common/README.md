# common

Common infrastructure resources for application workloads.

- **Project**: `ureuzy-common`
- **Workspace**: `google-cloud-terraform-common`

## Resources

| File | Description |
|------|-------------|
| projects.tf | Project data source and API enablement |
| apikeys.tf | API keys: Maps JavaScript API for home.ureuzy.io (300 loads a day), YouTube Data API for common-api (kept in Secret Manager) |
| cloudrun.tf | Cloud Run services and jobs |
| cloudbuild.tf | Cloud Build triggers (GitHub push to main) |
| clouddeploy.tf | Cloud Deploy pipelines and targets |
| gke.tf | GKE Autopilot cluster, commented out (not created) |
| schedulers.tf | Cloud Scheduler jobs for periodic Cloud Run and workflow execution |
| workflows.tf | Workflows (`photo-pipeline`: runs the photo jobs in order and asks common-api to notify phones about new mitene photos, source in `workflows/`) |
| serviceaccounts.tf | Service accounts (managed via `for_each`) |
| iam.tf | IAM bindings and public access settings |
| secrets.tf | Secret Manager secrets (managed via `for_each`) |
| artifactregistry.tf | Artifact Registry (Docker) with cleanup policy |
| storage.tf | Cloud Storage buckets |
| pubsub.tf | Pub/Sub topics and subscriptions |
| monitoring.tf | Monitoring and alerting, and the common-api dashboard (`dashboards/common-api.json`) |

## Cloud Run Services

| Name | Type | Scheduler |
|------|------|-----------|
| mitene-downloader | Job | photo-pipeline workflow (daily 0:00 JST) |
| billing-monitor | Job | Daily 0:00 JST |
| photo-tagger | Job | photo-pipeline workflow, after mitene-downloader |
| face-indexer | Job | photo-pipeline workflow, after mitene-downloader |
| growth-video | Job | Run by common-api (growth videos) |
| activity-analyzer | Job | Weekly Mon 0:00 JST |
| ai-reporter | Job | Daily 0:00 JST |
| ai-sensei-daily-poster | Job | Daily 9:00 JST |
| ai-sensei-event-handler | Service | - |
| audit-alert | Service | - |
| common-api | Service | - |
| finance-api | Service | - (household finance app `finance.ureuzy.io`; its own bucket `ureuzy-finance`) |

The `photo-cdn` Cloudflare Worker (cloud_functions `photo-cdn/`) is not on Cloud Run. Cloud Build deploys it with wrangler, using the `cloudflare-photo-cdn-token` secret, and gives it the `photo-cdn-gcs-hmac` and `photo-cdn-signing-key` secrets.

Original videos that the family re-uploads are not in Cloud Storage but in the Cloudflare R2 bucket `ureuzy-family-originals` (cloudflare-terraform). common-api reads and writes it through the S3-compatible API with the keys in the `r2-originals-access-key-id` and `r2-originals-secret-access-key` secrets.

## Architecture

### Runtime

![Runtime architecture](../docs/common-runtime.drawio.svg)

Buckets: what goes in which one, and who reads and writes it, is in `STORAGE.md` in `ureuzy/cloud_functions`.

### CI/CD

![CI/CD](../docs/common-cicd.drawio.svg)

Cloud Run Job/Service definitions (`job.yaml` / `service.yaml`) live in `ureuzy/cloud_functions`; Terraform only imports them and ignores `template` changes. The dashed Slack edge is inferred from the Slack secrets, not defined in Terraform; the jobs and the photo-pipeline workflow post to Slack too (not drawn).

Secret Manager and Monitoring are drawn without edges: most Cloud Run apps read secrets, and the alerts and the common-api dashboard watch them. See the [root README](../README.md) for the organization-wide view. Both diagrams are draw.io files; to change them, see Documentation in [DEVELOPMENT.md](../DEVELOPMENT.md#documentation).
