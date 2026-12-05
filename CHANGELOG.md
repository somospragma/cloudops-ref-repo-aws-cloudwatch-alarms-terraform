# Changelog

## [Unreleased]

## [1.1.0] - Propuesto

### Added
- `alarm_name_override` (opcional, por alarma): nombre físico exacto de la alarma. Permite adoptar alarmas existentes con `moved` sin recrearlas. Si se omite, el nombre sigue siendo `{client}-{project}-{environment}-cw-alarm-{key}`. El tag `Name` sigue al nombre efectivo. Máx 255 caracteres.
- `tests/`: pruebas con `terraform test` y `mock_provider` (retrocompatibilidad de nombres, claves y atributos; metric math; `alarm_name_override`). Solo para desarrollo; requieren Terraform >= 1.7.
- README: ejemplo de alarma con metric math y sección de adopción de alarmas existentes.

### Fixed
- Las alarmas con `metric_queries` fallaban con `"dimensions": conflicts with metric_query` porque el módulo enviaba siempre `dimensions` (`{}` por el `optional` con default). Ahora `dimensions` se envía como `null` cuando la alarma usa `metric_queries`.

### Changed
- `variables.tf`: nueva validación de `alarm_config`: una alarma con `metric_queries` no admite `metric_name`, `namespace`, `period`, `statistic` ni `dimensions` no vacío (el provider AWS los rechaza junto con `metric_query`, así que esa combinación ya fallaba antes; ahora el error es claro y temprano). `dimensions` vacío se acepta porque su default `{}` no se distingue de "no informado".
- `main.tf`: precondition que impide que dos alarmas resuelvan al mismo nombre físico (p. ej. dos `alarm_name_override` iguales, o un override igual al nombre estándar de otra clave): `PutMetricAlarm` crea o actualiza, así que ambas instancias pelearían por la misma alarma. Sin overrides los nombres estándar ya son únicos (derivan de las claves del mapa).
- `versions.tf`: `required_version` baja de `>= 1.14.0` a `>= 1.3.5`. El módulo usa `optional()` con valores por defecto (Terraform 1.3; verificado: 1.2.9 rechaza la sintaxis), `lifecycle.precondition` (1.2) y `alltrue` (0.14). El piso es 1.3.5 y no 1.3.0 porque Terraform 1.3.4 entra en pánico al aplicar defaults de `optional` anidados en `metric_queries` cuando la lista mezcla expresiones y métricas (corregido en 1.3.5, hashicorp/terraform#32178); 1.3.0 a 1.3.3 y 1.3.5 en adelante validan. No se usa ninguna característica de 1.14. Bajar el piso no afecta a quien ya usa versiones superiores.

### Compatibilidad
- Retrocompatible. Una configuración que no usa `alarm_name_override` produce el mismo plan que v1.0.0: mismas claves de `for_each`, mismos nombres físicos y tag `Name`, mismos atributos en alarmas simples.
- Las alarmas con `metric_queries` no funcionaban en v1.0.0 (el provider rechazaba el plan), por lo que no hay consumidores existentes afectados por el fix ni por la nueva validación, que solo rechaza esa combinación.
- Matiz: Terraform descartaba en silencio los atributos no declarados en el tipo de `alarm_config`. Quien ya pasara `alarm_name_override` (sin efecto hasta ahora) verá que se aplica: la alarma cambiaría de nombre físico, lo que implica reemplazarla.
- Sin cambios en variables, outputs ni recursos existentes. `required_version` solo se relaja.

## [1.0.0] - 2026-11-03

### Added
- Recurso `aws_cloudwatch_metric_alarm` con `for_each` para alarmas dinámicas.
- Soporte para `metric_queries` con bloques `dynamic` anidados.
- Variables de gobernanza (`client`, `project`, `environment`).
- Nomenclatura estándar `{client}-{project}-{environment}-cw-alarm-{key}`.
- Directorio `sample/` con ejemplo funcional (PC-IAC-026) y `terraform.tfvars.sample`.

### Changed
- `environment` acepta `dev`, `qa`, `staging`, `pdn`, `prod`, `poc`.
- Límites de longitud en `client` (máx 10) y `project` (máx 15) por PC-IAC-003.
- `versions.tf`: `required_version >= 1.14.0`, `aws >= 4.31.0`.
- `sample/`: etiquetas vía `common_tags` en `default_tags` del provider (sin tags quemadas).
