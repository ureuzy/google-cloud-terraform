data "google_service_account" "finance_api" {
  project    = "ureuzy-common"
  account_id = "finance-api"
}

data "google_service_account" "common_api" {
  project    = "ureuzy-common"
  account_id = "common-api"
}

data "google_service_account" "billing_monitor" {
  project = "ureuzy-common"
  account_id = "billing-monitor"
}