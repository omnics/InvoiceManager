# ---------------------------------------------------------------------------
# AdminWeb custom domain
#
# The omnics.tech zone is hosted by Microsoft 365, which has no API for its DNS
# records, so the CNAME and asuid TXT records are created by hand (see "AdminWeb
# custom domain" in docs/deployment.md). They must exist before this is enabled.
# ---------------------------------------------------------------------------

resource "azurerm_container_app_custom_domain" "adminweb" {
  count            = var.adminweb_custom_domain_enabled ? 1 : 0
  name             = local.adminweb_custom_fqdn
  container_app_id = azurerm_container_app.adminweb.id

  lifecycle {
    # Set asynchronously by the certificate binding below; without this Terraform
    # would try to recreate the hostname on every apply.
    ignore_changes = [certificate_binding_type, container_app_environment_certificate_id]
  }
}

resource "azurerm_container_app_environment_managed_certificate" "adminweb" {
  count                        = var.adminweb_custom_domain_enabled ? 1 : 0
  name                         = local.adminweb_managed_certificate_name
  container_app_environment_id = azurerm_container_app_environment.main.id
  subject_name                 = local.adminweb_custom_fqdn
  domain_control_validation    = "CNAME"

  depends_on = [azurerm_container_app_custom_domain.adminweb]
}

# azurerm issues the certificate but does not attach it to the hostname
# (hashicorp/terraform-provider-azurerm#27362), so set the binding through azapi.
# azapi reads the app, merges this body in (customDomains entries match by name) and PUTs
# the whole app back. The read omits secret values, so revisit this if the app gains secrets.
resource "azapi_update_resource" "adminweb_custom_domain_binding" {
  count       = var.adminweb_custom_domain_enabled ? 1 : 0
  type        = "Microsoft.App/containerApps@2025-07-01"
  resource_id = azurerm_container_app.adminweb.id

  body = {
    properties = {
      configuration = {
        ingress = {
          customDomains = [
            {
              name          = local.adminweb_custom_fqdn
              certificateId = azurerm_container_app_environment_managed_certificate.adminweb[0].id
              bindingType   = "SniEnabled"
            }
          ]
        }
      }
    }
  }
}
