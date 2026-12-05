###########################################################
# Alarmas con metric_queries (metric math): el provider rechaza
# `dimensions` (y metric_name/namespace/period/statistic) junto con
# metric_query ("conflicts with metric_query"), por lo que el módulo
# debe pasarlos como null cuando la alarma usa metric_queries.
###########################################################

mock_provider "aws" {
  alias = "project"
}

variables {
  client      = "acme"
  project     = "demo"
  environment = "dev"

  alarm_config = {
    "waf-blocked" = {
      alarm_description   = "Suma de peticiones bloqueadas por varias reglas"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 3
      datapoints_to_alarm = 2
      threshold           = 100
      treat_missing_data  = "notBreaching"
      metric_queries = [
        {
          id          = "total"
          expression  = "SUM(METRICS())"
          label       = "Total bloqueadas"
          return_data = true
        },
        {
          id          = "r1"
          return_data = false
          metric = {
            metric_name = "BlockedRequests"
            namespace   = "AWS/WAFV2"
            period      = 300
            stat        = "Sum"
            dimensions  = { WebACL = "acl", Rule = "regla-1", Region = "us-east-1" }
          }
        },
        {
          id          = "r2"
          return_data = false
          metric = {
            metric_name = "BlockedRequests"
            namespace   = "AWS/WAFV2"
            period      = 300
            stat        = "Sum"
            dimensions  = { WebACL = "acl", Rule = "regla-2", Region = "us-east-1" }
          }
        }
      ]
    }
    "simple" = {
      alarm_description   = "Alarma simple en el mismo mapa"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 1
      threshold           = 5
      metric_name         = "Errors"
      namespace           = "AWS/Lambda"
      period              = 60
      statistic           = "Sum"
      dimensions          = { FunctionName = "fn" }
    }
  }
}

run "metric_math_no_envia_atributos_de_metrica_simple" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["waf-blocked"].dimensions == null
    error_message = "dimensions debe ser null cuando hay metric_queries"
  }

  assert {
    condition = (
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].metric_name == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].namespace == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].period == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].statistic == null
    )
    error_message = "metric_name, namespace, period y statistic deben ser null cuando hay metric_queries"
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.alarm["waf-blocked"].metric_query) == 3
    error_message = "Deben conservarse las 3 metric_query"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["waf-blocked"].threshold == 100
    error_message = "threshold se mantiene (es compatible con metric_query)"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["simple"].dimensions == tomap({ FunctionName = "fn" })
    error_message = "Una alarma simple del mismo mapa no debe verse afectada"
  }
}

run "metric_queries_con_metric_name_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_description   = "metric_queries junto con metric_name"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        metric_name         = "X"
        metric_queries = [
          {
            id          = "e1"
            expression  = "SUM(METRICS())"
            return_data = true
          },
          {
            id          = "m1"
            return_data = false
            metric = {
              metric_name = "Errors"
              namespace   = "AWS/Lambda"
              period      = 60
              stat        = "Sum"
            }
          }
        ]
      }
    }
  }

  expect_failures = [var.alarm_config]
}

run "metric_queries_con_namespace_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_description   = "metric_queries junto con namespace"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        namespace           = "Y"
        metric_queries = [
          {
            id          = "e1"
            expression  = "SUM(METRICS())"
            return_data = true
          },
          {
            id          = "m1"
            return_data = false
            metric = {
              metric_name = "Errors"
              namespace   = "AWS/Lambda"
              period      = 60
              stat        = "Sum"
            }
          }
        ]
      }
    }
  }

  expect_failures = [var.alarm_config]
}

run "metric_queries_con_period_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_description   = "metric_queries junto con period"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        period              = 60
        metric_queries = [
          {
            id          = "e1"
            expression  = "SUM(METRICS())"
            return_data = true
          },
          {
            id          = "m1"
            return_data = false
            metric = {
              metric_name = "Errors"
              namespace   = "AWS/Lambda"
              period      = 60
              stat        = "Sum"
            }
          }
        ]
      }
    }
  }

  expect_failures = [var.alarm_config]
}

run "metric_queries_con_statistic_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_description   = "metric_queries junto con statistic"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        statistic           = "Sum"
        metric_queries = [
          {
            id          = "e1"
            expression  = "SUM(METRICS())"
            return_data = true
          },
          {
            id          = "m1"
            return_data = false
            metric = {
              metric_name = "Errors"
              namespace   = "AWS/Lambda"
              period      = 60
              stat        = "Sum"
            }
          }
        ]
      }
    }
  }

  expect_failures = [var.alarm_config]
}

run "metric_queries_con_dimensions_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_description   = "metric_queries junto con dimensions"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        dimensions          = { A = "b" }
        metric_queries = [
          {
            id          = "e1"
            expression  = "SUM(METRICS())"
            return_data = true
          },
          {
            id          = "m1"
            return_data = false
            metric = {
              metric_name = "Errors"
              namespace   = "AWS/Lambda"
              period      = 60
              stat        = "Sum"
            }
          }
        ]
      }
    }
  }

  expect_failures = [var.alarm_config]
}
