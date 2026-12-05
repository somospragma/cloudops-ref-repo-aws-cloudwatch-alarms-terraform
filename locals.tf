###################################################
# Variables Locales
###################################################

locals {
  governance_prefix = "${var.client}-${var.project}-${var.environment}"

  # Nombre final de la alarma: override exacto, o <cliente>-<proyecto>-<entorno>-cw-alarm-<clave>
  alarm_names = {
    for k, v in var.alarm_config : k => (
      v.alarm_name_override != "" ? v.alarm_name_override : "${local.governance_prefix}-cw-alarm-${k}"
    )
  }
}
