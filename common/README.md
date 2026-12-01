# common

Common infrastructure resources for application workloads.

- **Project**: `ureuzy-common`
- **Workspace**: `google-cloud-terraform-common`

## Resources

| File | Description |
|------|-------------|
| projects.tf | Project data source and API enablement |
| cloudrun.tf | Cloud Run services and jobs |
| cloudbuild.tf | Cloud Build triggers (GitHub push to main) |
| clouddeploy.tf | Cloud Deploy pipelines and targets |
| gke.tf | GKE Autopilot cluster |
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

```mermaid
flowchart TB
  user(["Browser<br/>home.ureuzy.io"])
  fuser(["Browser<br/>finance.ureuzy.io"])
  cfai(["Cloudflare Workers AI<br/>(cloudflare-terraform)"])
  r2[("Cloudflare R2<br/>ureuzy-family-originals<br/>(cloudflare-terraform)")]
  slack(["Slack"])
  awsbill[("AWS billing export (S3)<br/>(aws-terraform)")]
  cfbill(["Cloudflare Billable Usage API<br/>(cloudflare-terraform)"])

  subgraph org["Organization: ureuzy.io"]
    direction TB
    orgsink["Org Log Sink<br/>all audit logs"]

    subgraph sys["ureuzy-org-system"]
      logs[("Cloud Logging<br/>audit logs")]
      iamsink["Log Sink<br/>SetIamPolicy only"]
      bq[("BigQuery<br/>gcp_billing_export")]
    end

    subgraph common["ureuzy-common"]
      sched["Cloud Scheduler"]
      wf["Workflows<br/>photo-pipeline daily 0:00"]
      pubsub["Pub/Sub<br/>audit-alert"]
      subgraph jobs["Cloud Run Jobs"]
        mitene["mitene-downloader<br/>photo-pipeline 1st"]
        billing["billing-monitor<br/>daily 0:00"]
        tagger["photo-tagger<br/>photo-pipeline 2nd"]
        faces["face-indexer<br/>photo-pipeline 2nd"]
        growth["growth-video<br/>run by common-api"]
        activity["activity-analyzer<br/>weekly Mon 0:00"]
        reporter["ai-reporter<br/>daily 0:00"]
        poster["ai-sensei-daily-poster<br/>daily 9:00"]
      end
      subgraph svcs["Cloud Run Services"]
        audit["audit-alert<br/>internal only"]
        api["common-api<br/>public"]
        handler["ai-sensei-event-handler<br/>public"]
        finapi["finance-api<br/>public"]
      end
      photos[("GCS<br/>ureuzy-family-photos")]
      findata[("GCS<br/>ureuzy-finance")]
      cache[("GCS<br/>ureuzy-odekake-cache")]
      gapis["Maps / Places / Routes /<br/>YouTube APIs"]
    end

    subgraph ai["ureuzy-ai"]
      vertex["Vertex AI / Gemini<br/>cache disabled"]
      fs[("Firestore")]
    end
  end

  orgsink --> logs --> iamsink --> pubsub -->|push| audit
  sched --> jobs
  sched --> wf -->|run in order| mitene & tagger & faces
  api -->|run| wf

  billing -->|read| bq
  billing -->|ID token → AWS role| awsbill
  billing -->|cloudflare-billing-token| cfbill
  mitene -->|write| photos
  tagger -->|thumbnails / photo-tags| photos
  tagger -->|thumbnails| cfai
  faces -->|photos / faces| photos
  growth -->|photos / growth| photos
  api -->|run| growth
  reporter & poster --> vertex
  handler --> vertex & fs
  api --> photos & cache & gapis & vertex
  api -->|r2-originals keys| r2
  api -->|usage page| awsbill & cfbill

  user --> api
  fuser --> finapi --> findata
  user -->|signed URL| photos & r2
  user -->|Maps JS key| gapis
  slack -->|events| handler
  jobs & audit -.->|notify| slack
```

### CI/CD

```mermaid
flowchart LR
  gh["GitHub<br/>ureuzy/cloud_functions"]
  tfc["Terraform Cloud<br/>org: ureuzy"]

  subgraph sys["ureuzy-org-system"]
    wif["Workload Identity Federation"]
  end

  subgraph common["ureuzy-common"]
    cb["Cloud Build<br/>trigger per app dir<br/>push to main"]
    ar[("Artifact Registry<br/>common / keep latest 5")]
    cd["Cloud Deploy<br/>pipeline per app"]
    run["Cloud Run<br/>Jobs / Services"]
  end

  gh --> cb --> ar
  cb --> cd --> run
  ar -.->|image| run
  tfc -->|OIDC| wif -->|terraform apply| common
```

Cloud Run Job/Service definitions (`job.yaml` / `service.yaml`) live in `ureuzy/cloud_functions`; Terraform only imports them and ignores `template` changes. Dotted Slack edges are inferred from the Slack secrets, not defined in Terraform.

Not drawn: Secret Manager (used by most Cloud Run apps) and the Monitoring alert. See the [root README](../README.md) for the organization-wide view.
