# ai

AI Platform resources and permissions.

- **Project**: `ureuzy-ai`
- **Workspace**: `google-cloud-terraform-ai`

## Resources

| File | Description |
|------|-------------|
| projects.tf | Project data source and API enablement |
| firestore.tf | Firestore database (Native mode) |
| vertexai.tf | Vertex AI cache config: generative AI caching turned off, so photos and text sent to Gemini are not kept on Google's side |
| iam.tf | IAM bindings (Vertex AI permissions for service accounts) |
| serviceaccounts.tf | Data sources for service accounts defined in common |
