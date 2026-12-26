resource "dynatrace_ingest_enrichment_config" "manoj" {
  type         = "CUSTOM"
  value_source = "Manoj"
  target       = "primary_tags.role"
  condition    = "isNotNull(os.arch)"
}
