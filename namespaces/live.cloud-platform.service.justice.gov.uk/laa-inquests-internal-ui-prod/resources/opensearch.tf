module "opensearch_alert" {
    source = "github.com/ministryofjustice/cloud-platform-terraform-opensearch-alert?ref=1.0.2" #use the latest version
    secret_name                    = "live-laa-inquests-internal-ui-prod-807fc725ad085900"
    secret_key                     = "url"
    environment_name               = var.environment
    slack_channel_name             = "laa-inquests-prod-alerts"
    slack_channel_name_description = "Channel for laa inquests production alerts "
    opensearch_alert_name          = "laa-inquests-internal-ui-prod-alert"
    opensearch_alert_enabled       = true
    monitor_period_interval        = "15"
    monitor_period_unit            = "MINUTES"
    alert_query                    = jsonencode(
    {
        "sort": [
            {
            "@timestamp": {
                "order": "desc",
                "unmapped_type": "boolean"
            }
            }
        ],
        "size": 500,
        "version": true,
        "aggs": {
            "2": {
            "date_histogram": {
                "field": "@timestamp",
                "fixed_interval": "1m",
                "time_zone": "Europe/London",
                "min_doc_count": 1
            }
            }
        },
        "stored_fields": [
            "*"
        ],
        "script_fields": {},
        "docvalue_fields": [
            {
            "field": "@timestamp",
            "format": "date_time"
            },
            {
            "field": "kubernetes.annotations.kubectl_kubernetes_io/restartedAt",
            "format": "date_time"
            }
        ],
        "_source": {
            "excludes": []
        },
        "query": {
            "bool": {
            "must": [],
            "filter": [
                {
                "bool": {
                    "filter": [
                    {
                        "bool": {
                        "should": [
                            {
                            "match_phrase": {
                                "kubernetes.namespace_name": "laa-inquests-internal-ui-prod"
                            }
                            }
                        ],
                        "minimum_should_match": 1
                        }
                    },
                    {
                        "bool": {
                        "filter": [
                            {
                            "bool": {
                                "should": [
                                {
                                    "bool": {
                                    "should": [
                                        {
                                        "match_phrase": {
                                            "log": "level error"
                                        }
                                        }
                                    ],
                                    "minimum_should_match": 1
                                    }
                                },
                                {
                                    "bool": {
                                    "should": [
                                        {
                                        "query_string": {
                                            "fields": [
                                            "log.keyword"
                                            ],
                                            "query": "ERROR*"
                                        }
                                        }
                                    ],
                                    "minimum_should_match": 1
                                    }
                                }
                                ],
                                "minimum_should_match": 1
                            }
                            },
                            {
                            "bool": {
                                "must_not": {
                                "bool": {
                                    "filter": [
                                    {
                                        "bool": {
                                        "should": [
                                            {
                                            "match_phrase": {
                                                "log": "exception_message\\:invalid csrf token, event\\:http_request_failed"
                                            }
                                            }
                                        ],
                                        "minimum_should_match": 1
                                        }
                                    },
                                    {
                                        "bool": {
                                        "should": [
                                            {
                                            "bool": {
                                                "should": [
                                                {
                                                    "match_phrase": {
                                                    "log": "route\"\\: \"\\/\"\\,\"method"
                                                    }
                                                }
                                                ],
                                                "minimum_should_match": 1
                                            }
                                            },
                                            {
                                            "bool": {
                                                "should": [
                                                {
                                                    "bool": {
                                                    "should": [
                                                        {
                                                        "match_phrase": {
                                                            "log": "route\"\\:\"\\/mcp\\/"
                                                        }
                                                        }
                                                    ],
                                                    "minimum_should_match": 1
                                                    }
                                                },
                                                {
                                                    "bool": {
                                                    "should": [
                                                        {
                                                        "match_phrase": {
                                                            "log": "route\"\\:\"\\/api\\/mcp\\/"
                                                        }
                                                        }
                                                    ],
                                                    "minimum_should_match": 1
                                                    }
                                                }
                                                ],
                                                "minimum_should_match": 1
                                            }
                                            }
                                        ],
                                        "minimum_should_match": 1
                                        }
                                    }
                                    ]
                                }
                                }
                            }
                            }
                        ]
                        }
                    }
                    ]
                }
                },
                {
                "range": {
                    "@timestamp": {
                        "from": "{{period_end}}||-15m",
                        "to": "{{period_end}}",
                        "format": "epoch_millis"
                    }
                }
                }
            ],
            "should": [],
            "must_not": []
            }
        },
        "highlight": {
            "pre_tags": [
            "@opensearch-dashboards-highlighted-field@"
            ],
            "post_tags": [
            "@/opensearch-dashboards-highlighted-field@"
            ],
            "fields": {
            "*": {}
            },
            "fragment_size": 2147483647
        }
        }
  )
    trigger_name                   = "laa-inquests-internal-ui-prod-errors-detected"
    serverity                      = "1"
    query_source                   = "ctx.results[0].hits.total.value > 0"
    action_name                    = "laa-inquests-internal-ui-prod-action"
    slack_message_subject          = ":warning: Errors detected in laa-iqnuests-internal-ui-prod application :warning:"
    slack_message_template         = "Monitor {{ctx.monitor.name}} just entered alert status. Please investigate the issue.\n- Trigger: {{ctx.trigger.name}}\n- Severity: {{ctx.trigger.severity}}\n- Dashboard: https://app-logs.cloud-platform.service.justice.gov.uk/_dashboards/app/data-explorer/discover#?_a=(discover:(columns:!(_source),isDirty:!f,sort:!()),metadata:(indexPattern:bb90f230-0d2e-11ef-bf63-53113938c53a,view:discover))&_q=(filters:!(),query:(language:kuery,query:'kubernetes.namespace_name:%22laa-inquests-internal-ui-prod%22%20AND%20(log:%22level%20error%22%20OR%20log.keyword:ERROR*)%20AND%20NOT%20(log:%22exception_message%5C%5C:invalid%20csrf%20token,%20event%5C%5C:http_request_failed%22%20AND%20(log:%20%22route%5C%22%5C%5C:%20%5C%22%5C%5C%2F%5C%22%5C%5C,%5C%22method%22%20OR%20log:%22route%5C%22%5C%5C:%5C%22%5C%5C%2Fmcp%5C%5C%2F%22%20OR%20%22route%5C%22%5C%5C:%5C%22%5C%5C%2Fapi%5C%5C%2Fmcp%5C%5C%2F%22))'))&_g=(filters:!(),refreshInterval:(pause:!t,value:0),time:(from:now-15m,to:now))" 
    alert_throttle_enabled         = true
    throttle_value                 = 60
    throttle_unit                  = "MINUTES"
  }