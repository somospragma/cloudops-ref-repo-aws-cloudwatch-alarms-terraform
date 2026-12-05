###########################################################
# Retrocompatibilidad: configuración que NO usa lo nuevo
# (sin alarm_name_override; alarmas simples).
# Los valores esperados son literales calculados a partir del código
# de v1.0.0; la misma prueba debe pasar en v1.0.0 y en esta rama.
###########################################################

mock_provider "aws" {
  alias = "project"
}

variables {
  client      = "acme"
  project     = "demo"
  environment = "dev"

  alarm_config = {
    "ec2-web01-high-cpu" = {
      alarm_description   = "CPU alta"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      threshold           = 85
      metric_name         = "CPUUtilization"
      namespace           = "AWS/EC2"
      period              = 300
      statistic           = "Average"
      datapoints_to_alarm = 2
      treat_missing_data  = "notBreaching"
      dimensions          = { InstanceId = "i-0123456789abcdef0" }
      additional_tags     = { Criticality = "High" }
    }
    "sin-dimensiones" = {
      alarm_description   = "Alarma simple sin dimensiones"
      comparison_operator = "LessThanThreshold"
      evaluation_periods  = 1
      threshold           = 1
      metric_name         = "Invocations"
      namespace           = "AWS/Lambda"
      period              = 60
      statistic           = "Sum"
    }
  }
}

run "nombres_claves_y_atributos_simples" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = join(",", sort(keys(aws_cloudwatch_metric_alarm.alarm))) == "ec2-web01-high-cpu,sin-dimensiones"
    error_message = "Las claves de for_each deben ser las claves de alarm_config"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].alarm_name == "acme-demo-dev-cw-alarm-ec2-web01-high-cpu"
    error_message = "Nombre físico distinto al de v1.0.0"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["sin-dimensiones"].alarm_name == "acme-demo-dev-cw-alarm-sin-dimensiones"
    error_message = "Nombre físico distinto al de v1.0.0"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].tags["Name"] == "acme-demo-dev-cw-alarm-ec2-web01-high-cpu"
    error_message = "El tag Name debe ser igual al nombre"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].tags["Criticality"] == "High"
    error_message = "additional_tags debe seguir aplicándose"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].dimensions == tomap({ InstanceId = "i-0123456789abcdef0" })
    error_message = "Las dimensiones de una alarma simple deben pasarse tal cual"
  }

  assert {
    condition = (
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].metric_name == "CPUUtilization" &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].namespace == "AWS/EC2" &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].period == 300 &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].statistic == "Average" &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].threshold == 85 &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].datapoints_to_alarm == 2 &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].treat_missing_data == "notBreaching" &&
      aws_cloudwatch_metric_alarm.alarm["ec2-web01-high-cpu"].actions_enabled == true
    )
    error_message = "Atributos de la alarma simple distintos a v1.0.0"
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.alarm["sin-dimensiones"].dimensions) == 0
    error_message = "Sin dimensiones el recurso recibe un mapa vacío, como en v1.0.0"
  }
}
