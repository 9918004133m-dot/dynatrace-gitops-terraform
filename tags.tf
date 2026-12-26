resource "dynatrace_ingest_enrichment_config" "example" {
  type         = "CUSTOM"
  value_source = "Manojtags"
  target       = "primary_tags.role"
  condition    = "isNotNull(os.architecture)"
}
