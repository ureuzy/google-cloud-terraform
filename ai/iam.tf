# For AI Reporter SA Permissions

resource "google_project_iam_member" "ai_reporter" {
  for_each = toset([
    "roles/aiplatform.user",
  ])
  project = data.google_project.main.project_id
  role    = each.value
  member  = "serviceAccount:${data.google_service_account.ai_reporter.email}"
}

# For AI Sensei SA Permissions
resource "google_project_iam_member" "ai_sensei" {
  for_each = toset([
    "roles/aiplatform.user",
    "roles/datastore.user",
  ])
  project = data.google_project.main.project_id
  role    = each.value
  member  = "serviceAccount:${data.google_service_account.ai_sensei.email}"
}

# For common-api SA Permissions (おでかけ提案で Gemini を使う)
resource "google_project_iam_member" "common_api" {
  for_each = toset([
    "roles/aiplatform.user",
  ])
  project = data.google_project.main.project_id
  role    = each.value
  member  = "serviceAccount:${data.google_service_account.common_api.email}"
}

# For finance-api SA Permissions (家計アプリで、決まった形で読めない明細 (アメックスの CSV・PDF など) を Gemini に読ませる)
resource "google_project_iam_member" "finance_api" {
  for_each = toset([
    "roles/aiplatform.user",
  ])
  project = data.google_project.main.project_id
  role    = each.value
  member  = "serviceAccount:${data.google_service_account.finance_api.email}"
}
