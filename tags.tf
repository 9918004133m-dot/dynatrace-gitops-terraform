resource "dynatrace_ingest_enrichment_config" "babu" {
  type         = "CUSTOM"
  value_source = "babu"
  target       = "primary_tags.role"
  condition    = "isNotNull(os.role)"
}
