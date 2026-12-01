# Prepare: https://docs.cloud.google.com/build/docs/automating-builds/github/connect-repo-github?hl=ja&generation=2nd-gen
resource "google_cloudbuildv2_repository" "cloud_functions" {
  location          = "asia-northeast1"
  name              = "cloud-functions"
  parent_connection = "github"
  remote_uri        = "https://github.com/ureuzy/cloud_functions.git"
}

resource "google_cloudbuild_trigger" "mitene_downloader" {
  location        = "asia-northeast1"
  name            = "mitene-downloader"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["mitene-downloader/**"]
  ignored_files  = ["mitene-downloader/**/*.md"]
  filename       = "mitene-downloader/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "mitene-downloader"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.mitene_downloader.name
  }
}

resource "google_cloudbuild_trigger" "photo_tagger" {
  location        = "asia-northeast1"
  name            = "photo-tagger"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["photo-tagger/**"]
  ignored_files  = ["photo-tagger/**/*.md"]
  filename       = "photo-tagger/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "photo-tagger"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.photo_tagger.name
  }
}

resource "google_cloudbuild_trigger" "face_indexer" {
  location        = "asia-northeast1"
  name            = "face-indexer"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["face-indexer/**"]
  ignored_files  = ["face-indexer/**/*.md"]
  filename       = "face-indexer/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "face-indexer"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.face_indexer.name
  }
}

resource "google_cloudbuild_trigger" "growth_video" {
  location        = "asia-northeast1"
  name            = "growth-video"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["growth-video/**"]
  ignored_files  = ["growth-video/**/*.md"]
  filename       = "growth-video/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "growth-video"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.growth_video.name
  }
}

resource "google_cloudbuild_trigger" "billing_monitor" {
  location        = "asia-northeast1"
  name            = "billing-monitor"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["billing-monitor/**"]
  ignored_files  = ["billing-monitor/**/*.md"]
  filename       = "billing-monitor/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "billing-monitor"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.billing_monitor.name
  }
}

resource "google_cloudbuild_trigger" "activity_analyzer" {
  location        = "asia-northeast1"
  name            = "activity-analyzer"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["activity-analyzer/**"]
  ignored_files  = ["activity-analyzer/**/*.md"]
  filename       = "activity-analyzer/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "activity-analyzer"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.activity_analyzer.name
  }
}

resource "google_cloudbuild_trigger" "audit_alert" {
  location        = "asia-northeast1"
  name            = "audit-alert"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["audit-alert/**"]
  ignored_files  = ["audit-alert/**/*.md"]
  filename       = "audit-alert/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "audit-alert"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.audit_alert.name
  }
}

resource "google_cloudbuild_trigger" "ai_reporter" {
  location        = "asia-northeast1"
  name            = "ai-reporter"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["ai-reporter/**"]
  ignored_files  = ["ai-reporter/**/*.md"]
  filename       = "ai-reporter/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "ai-reporter"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.ai_reporter.name
  }
}

resource "google_cloudbuild_trigger" "ai_sensei_daily_poster" {
  location        = "asia-northeast1"
  name            = "ai-sensei-daily-poster"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["ai-sensei/daily-poster/**"]
  ignored_files  = ["ai-sensei/daily-poster/**/*.md"]
  filename       = "ai-sensei/daily-poster/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "ai-sensei-daily-poster"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.ai_sensei_daily_poster.name
  }
}

resource "google_cloudbuild_trigger" "ai_sensei_event_handler" {
  location        = "asia-northeast1"
  name            = "ai-sensei-event-handler"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["ai-sensei/event-handler/**"]
  ignored_files  = ["ai-sensei/event-handler/**/*.md"]
  filename       = "ai-sensei/event-handler/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "ai-sensei-event-handler"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.ai_sensei_event_handler.name
  }
}

resource "google_cloudbuild_trigger" "common_api" {
  location        = "asia-northeast1"
  name            = "common-api"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["common-api/**"]
  ignored_files  = ["common-api/**/*.md"]
  filename       = "common-api/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "common-api"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.common_api.name
  }
}

# 写真を小さくして配る Cloudflare Worker。Cloud Run ではないので、Cloud Build が wrangler でデプロイする (Cloud Deploy は使わない)
resource "google_cloudbuild_trigger" "photo_cdn" {
  location        = "asia-northeast1"
  name            = "photo-cdn"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["photo-cdn/**"]
  ignored_files  = ["photo-cdn/**/*.md"]
  filename       = "photo-cdn/cloudbuild.yaml"
}

# 家計アプリの API。common-api と同じ形 (テスト → イメージ → Cloud Deploy)
resource "google_cloudbuild_trigger" "finance_api" {
  location        = "asia-northeast1"
  name            = "finance-api"
  service_account = google_service_account.service_accounts["cloudbuild"].id

  repository_event_config {
    repository = google_cloudbuildv2_repository.cloud_functions.id
    push {
      branch = "^main$"
    }
  }
  included_files = ["finance-api/**"]
  ignored_files  = ["finance-api/**/*.md"]
  filename       = "finance-api/cloudbuild.yaml"

  substitutions = {
    _REGION         = "asia-northeast1"
    _CONTAINER_NAME = "finance-api"
    _REPOSITORY     = google_artifact_registry_repository.common.name
    _PIPELINE_NAME  = google_clouddeploy_delivery_pipeline.finance_api.name
  }
}

