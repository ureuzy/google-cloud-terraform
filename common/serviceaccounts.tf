locals {
  service_accounts = {
    "mitene-downloader" = "Service Account for mitene downloader Cloud Run Job"
    "billing-monitor"   = "Service Account for the billing-monitor Cloud Run Job"
    "photo-tagger"      = "Service Account for the photo-tagger Cloud Run Job"
    "face-indexer"      = "Service Account for the face-indexer Cloud Run Job"
    "growth-video"      = "Service Account for the growth-video Cloud Run Job"
    "photo-pipeline"    = "Service Account for the photo-pipeline workflow (runs mitene-downloader, photo-tagger and face-indexer in order)"
    "activity-analyzer" = "Analyze unused service account"
    "audit-alert"       = "Service Account for Audit alert"
    "ai-reporter"       = "Service Account for the ai-reporter Cloud Run Job"
    "ai-sensei"         = "Service Account for the ai-sensei services (daily-poster and event-handler)"
    "common-api"        = "Service Account for the common-api Cloud Run Service"
    "finance-api"       = "Service Account for the finance-api Cloud Run Service (the household finance app)"
    "photo-cdn"         = "Service Account for the photo-cdn Cloudflare Worker (reads photos to resize them; HMAC key only)"
    "gke-common"        = "Service Account for GKE Autopilot cluster"
    "cloudbuild"        = "Custom Service Account for Cloud Build triggers"
    "clouddeploy"       = "Custom Service Account for Cloud Deploy operations"
  }
}

resource "google_service_account" "service_accounts" {
  for_each     = local.service_accounts
  account_id   = each.key
  display_name = each.key
  description  = each.value
}
