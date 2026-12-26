
   locals {
   event_name = "Authentication Service: High Response Time"
   }

   resource "dynatrace_davis_anomaly_detectors" "Authentication_Service_High_Response_Time" {
   enabled     = true
   source      = "Anomaly Detection"
   title       = "Authentication Service: High Response Time"
   description = "Raises an event if my service response time performance decreases"
   analyzer {
      name = "dt.statistics.ui.anomaly_detection.StaticThresholdAnomalyDetectionAnalyzer"
      input {
         analyzer_input_field {
         key   = "query"
         value =<<-EOT
            timeseries avg(dt.service.request.response_time), by:{dt.entity.service}
            | fieldsAdd name=entityName(dt.entity.service)
            | filter in(name, "AuthenticationService")
         EOT
         }
         analyzer_input_field {
         key   = "threshold"
         value = "3000000"
         }
         analyzer_input_field {
         key   = "alertCondition"
         value = "ABOVE"
         }
         analyzer_input_field {
         key   = "alertOnMissingData"
         value = "false"
         }
         analyzer_input_field {
         key   = "violatingSamples"
         value = "3"
         }
         analyzer_input_field {
         key   = "slidingWindow"
         value = "30"
         }
         analyzer_input_field {
         key   = "dealertingSamples"
         value = "15"
         }
      }
   }
   event_template {
      properties {
         property {
         key   = "dt.source_entity"
         value = "{dims:dt.entity.service}"
         }
         property {
         key   = "event.type"
         value = "PERFORMANCE_EVENT"
         }
         property {
         key   = "event.description"
         value =<<-EOT
            **Alert description** An anomaly was detected:
            An anomaly was detected on {metricname}. Within the sliding window, {violating_samples} violation samples were detected that were {alert_condition} the threshold of {threshold}.
         EOT
         }
         property {
         key   = "event.name"
         value = local.event_name
         }
         property {
         key   = "dt.owner"
         value = "myTeam"
         }
      }
   }
   execution_settings {
   }
   }

   resource "dynatrace_automation_workflow" "Authentication_Service_Email_Notification" {
   type          = "SIMPLE"
   private       = false
   title         = "Authentication Service: Email Notification"
   tasks {
      task {
         name        = "send_email"
         description = "Send email"
         action      = "dynatrace.email:send-email"
         input       = jsonencode({
               "bcc": [],
               "cc": [
                     "otherteam@mycompany.com"
               ],
               "content": "{{event()[\"event.description\"]}}\nAn alert has been raised, impacting the service: \n\nDetails:\nStatus:             {{event()[\"event.status\"]}}\nId:                 {{event()[\"event.id\"]}}\nTime:               {{event()[\"timestamp\"]}}\nCategory:           {{event()[\"event.category\"]}}\nImpacted service:   {{event()[\"dt.entity.service.name\"]}}\nResponsible team:   {{event()[\"dt.owner\"]}},\n",
               "environmentUrl": "{{ environment().url }}",
               "executionId": "{{ execution().id }}",
               "subject": "Dynatrace Alert",
               "taskId": "{{ task().id }}",
               "to": [
                     "myteam@mycompany.com"
               ]
         })
         position {
         x = 0
         y = 1
         }
      }
   }
   trigger {
      event {
         active = true
         config {
         davis_event {
            entity_tags_match = "all"
            names {
               name {
               name = local.event_name
               match = "equals"
               }
            }
         }
         }
      }
   }
   }
