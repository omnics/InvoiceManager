environment = "test"

redirect_uris = [
  "https://localhost:5001/signin-oidc"
]

# Default when Deploy-Infra.ps1 is run without -EnableGenerationTimer:true|false.
# Paused for the .NET 11 switchover (#171): set back to true once the 11.0 stack and the
# net11.0 package are both deployed to Test.
functions_generation_timer_enabled = false

monthly_budget_amount = 10

adminweb_dns_zone              = "omnics.tech"
adminweb_custom_domain_enabled = true
