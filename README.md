# Azure App Service monitoring

Deploy diagnostic settings, HTTP error alerts, latency and request volume alerts, and email notifications for existing Azure web apps.

Choose one deployment method for each environment.

- [Terraform](infra/terraform/azure/monitoring/README.md) supports multiple apps across resource groups in one subscription. Add every monitored app to the app list and set overrides for apps outside the default group.
- [Bicep](infra/bicep/monitoring/README.md) targets one app and its plan with an existing Log Analytics workspace.

Replace sample values in local copies of the example files. Review the deployment preview before applying. Keep state, credentials, local parameter files and saved plans out of version control.

Health status alerts require App Service Health Check to be configured on the target app. Verify notification delivery and log ingestion after deployment.
