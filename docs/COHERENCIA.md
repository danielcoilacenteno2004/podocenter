# Afirmaciones verificables de los documentos

Cada fila es algo que el informe o una práctica **afirma** sobre este
repositorio y que el jurado puede comprobar abriendo el código. Si cambias el
código, revisa esta tabla antes de cerrar el turno; si una afirmación deja de
ser cierta, corrige el documento en el mismo turno, no después.

El comando de la columna derecha devuelve el valor real. La columna «Estado»
dice cómo está la afirmación a la fecha de la última revisión (12/11/2026,
tras los insumos en la atención y el endurecimiento para producción; las
cifras de pruebas y cobertura se pusieron al día el 10/12/2026):

- **Cierta**: el código la confirma.
- **Fechada**: describe un corte pasado y sigue siendo cierta para ese corte.
- **No coincide**: el código dice otra cosa; hay que corregir el documento o
  el código.
- **Parcial**: una parte está construida y otra no.
- **Pendiente**: todavía no hay código que contrastar.

## Informe (Capítulos 1 y 2)

| Apartado | Afirma | Estado | Cómo comprobarlo |
|---|---|---|---|
| 2.6.5 | 32 pruebas, 90 % de cobertura | **Fechada** | En el commit del corte (`2d4a9b8`, 28/10) hay 32 pruebas: `git grep -hE "^def test_\|^    def test_" 2d4a9b8 -- 'backend/**/test_*.py' \| wc -l`. Hoy: 308 pruebas, 95.7 % de sentencias y 87.2 % de ramas, con Python 3.12 (`docs/pruebas/02_cobertura.txt`, 18/11/2026). En la rama `feat/rf16-rf07-rf18` (25/11, sin commit): 397 pruebas, 95.86 % de sentencias y 87.14 % de ramas. El 26/11, tras corregir DEF-25 a DEF-27: 408 pruebas, 96.50 % de sentencias y 88.16 % de ramas (`docs/pruebas/evidencia/`). El 10/12: **409 pruebas, 96.47 % de sentencias y 88.16 % de ramas**, con Python 3.12.16 y PostgreSQL 17.11 (sin evidencia guardada). |
| 2.6.3 | 29 commits entre el 15 y el 28 de octubre, 15 y 14 por integrante | **No coincide** | `git log --since=2026-10-15 --until=2026-10-29 --format=%an \| sort \| uniq -c` da **26 commits, 13 y 13**. La diferencia es anterior a Atenciones. |
| 2.6.3 | Nada entra a la rama de integración con el pipeline en rojo | **No coincide** | Desde el 28/10, `npm run lint` del trabajo `frontend` no podía pasar: no había `eslint.config.js` y ESLint 9 rechaza `--ext`. Se corrigió en `453ef9c`. Las ejecuciones en GitHub no se han revisado. |
| 2.2 | Python 3.12, Django 5.2 LTS, Django REST Framework | **Cierta** | `grep -E '^(Django\|djangorestframework)' requirements.txt` → 5.2.19 y 3.18.2; `grep FROM infra/Dockerfile` → `python:3.12-slim` |
| 2.2 | PostgreSQL 17 | **Cierta** | `grep image infra/docker-compose.yml .github/workflows/ci.yml` |
| 2.6.5, Tabla 58 | Mínimo exigido de cobertura: 80 % | **Cierta** | `grep cov-fail-under .github/workflows/ci.yml`. No está en `pyproject.toml`, como decía antes esta fila. |
| 2.6.6, Tabla 59 | Sprint 1: seguridad por fila sobre siete tablas | **Fechada** | Es la bitácora del Sprint 1 y sigue siendo cierta para ese sprint. Hoy son **catorce** (se suman `atencion`, `producto`, `stock`, `movimiento_inventario`, `servicio_insumo`, `recordatorio` y, el 25/11 en la rama `feat/rf16-rf07-rf18`, `configuracion_recordatorios`): `SELECT relname FROM pg_class WHERE relrowsecurity;` |
| 2.5 | Errores de negocio en formato RFC 9457 con campo `codigo` | **Cierta** | `backend/apps/core/errores.py` |
| 2.1.5, Tabla 38 | Los conflictos de negocio (cruce de cita, DNI duplicado, stock insuficiente) responden **409** | **No coincide** | Toda `ReglaDeNegocio` responde **422**: `grep -n "422" backend/apps/core/errores.py` |
| 2.1.5, Tabla 38 | `POST /atenciones` registra la atención como transacción | **Cierta** | `backend/apps/atenciones/views.py`; atomicidad probada en `test_si_falla_el_cierre_de_la_cita_no_queda_la_atencion` |
| 2.1.7, Tabla 39 | Restricción de exclusión sobre **profesional, sede y rango horario** | **No coincide** | La restricción es sobre profesional y rango, sin la sede: `grep -n -A4 "ExclusionConstraint(" backend/apps/citas/models.py` |
| 2.1.5, Tabla 38 | `GET /reportes/registro-diario` devuelve el consolidado de atenciones e ingresos del día | **Cierta** | `backend/apps/atenciones/views.py` (`RegistroDiario`); probado en `test_registro_diario.py`. Sin las ventas de inventario |
| 2.1.7, Tabla 39 | El registro diario se calcula a partir de las atenciones: no existe una tabla de ingresos que pueda descuadrar | **Cierta** | `registro_del_dia` en `backend/apps/atenciones/servicios.py` |
| 2.1.7, Tabla 39 | La atención descuenta stock, crea las salidas y marca la cita como atendida en una sola transacción, con bloqueo de fila sobre el stock | **Cierta** | `descontar_insumos` en `backend/apps/inventario/servicios.py`, llamado desde `registrar_atencion`; bloquea cada fila de stock con `select_for_update`. Probado en `backend/apps/atenciones/tests/test_insumos.py`, incluido que sin stock suficiente no queda nada registrado |
| 2.1.5, Tabla 38 | `POST /inventario/movimientos` y `GET /inventario/disponibilidad` | **Cierta** | `backend/apps/inventario/views.py`; probado en `test_inventario.py` |
| 2.3.3, diccionario de datos | `movimiento_inventario.tipo` con `CHECK (entrada, salida)`; `stock.cantidad` entero con `CHECK (>= 0)` y único por producto y sede | **No coincide** en el tipo | Los tipos son ENTRADA, AJUSTE, MERMA y SALIDA (Práctica 7, Tabla 13); la base no los restringe con un `CHECK` de valores, sino que exige que solo la salida tenga atención (`ck_movimiento_salida_con_atencion`). `stock` sí coincide: entero, `CHECK (>= 0)`, único por producto y sede (`backend/apps/inventario/models.py`). Hay que corregir el informe |
| 2.1.7, Tabla 39 | Las atenciones no se borran: se anulan con motivo, usuario y fecha | **Parcial** | No se pueden borrar (la API no tiene DELETE y el admin es de solo lectura), pero tampoco existe la anulación con motivo. |
| 1.11.5, Tabla 14, CU10 | Postcondición: atención vinculada a paciente, cita e inventario; stock y registro diario actualizados; cita atendida | **Cierta** | Atención ligada a paciente y cita, salidas de stock ligadas a la atención (`MovimientoInventario.atencion`), cita atendida y registro diario calculado desde las atenciones. Probado en `test_registrar_atencion.py`, `test_insumos.py` y `test_registro_diario.py` |
| 2.4.3, Verificación del RNF02 | Cuatro interacciones: abrir la cita, registrar, confirmar servicio e insumos, ingresar el monto y confirmar | **Parcial** | Con los insumos habituales precargados (CC-14) y aceptando el monto y los insumos sugeridos: **4 interacciones desde la cuadrícula**, la vista con que abre la agenda (pulsar la cita, «Registrar atención», escribir la observación y confirmar), medidas con Playwright el 18/11/2026 en Chromium, WebKit y a 390 px (`docs/pruebas/07_recorridos.txt`). **Desde la lista son 3**, porque el botón está en la fila (medidas el 12/11/2026). El diseño cuenta 4 porque incluye un paso de resumen que no está construido. Cada cambio sobre lo precargado suma interacciones. Falta la medición con la podóloga que exige el criterio de aceptación. |
| 1.11, RF07; Tabla 14, CU15 | Recordatorio automático al paciente 24 horas antes; temporizador cada quince minutos, solo con canal autorizado, hasta tres reintentos y sin duplicar | **No coincide** en el momento; **Parcial** en el envío | Desde el 25/11 (rama `feat/rf16-rf07-rf18`) el aviso es de **la víspera, a partir de la hora que fija cada centro**, no 24 horas antes: hay que corregir el informe. Temporizador cada quince minutos, canal autorizado, tres intentos y sin duplicar siguen ciertos (`pasada_del_planificador` y `enviar_recordatorios` en `backend/apps/citas/recordatorios.py`; `test_recordatorios.py`). El canal es intercambiable (`backend/apps/citas/canales.py`): correo por SES, WhatsApp manual o WhatsApp automático, este último vacío hasta CC-28. **No ha salido ningún mensaje real**: faltan las credenciales SMTP de SES y la aprobación del WhatsApp |
| Tabla 14, CU16 | El proveedor devuelve el estado de entrega por una llamada de retorno | **Pendiente** | No hay ruta de retorno: se guarda lo que responde la API al enviar |
| 1.11 | RF01–RF18 | **Cierta** | Los RF construidos son los de `docs/ESTADO.md`; el informe no afirma que estén todos implementados |

## Práctica N.° 7

| Apartado | Afirma | Estado | Cómo comprobarlo |
|---|---|---|---|
| Tabla 1 | 29 pantallas diseñadas | **Cierta** | El documento dice «Se construye», no «construida». Construidas **25**: P01, P03, P04, P05, P08, P09, P10, P11, P12, P15, P16, P17, P18, P19, P20 y P21 en `frontend/src/views/` (los formularios P26, P27, P28 y P29 van como ventana dentro de su listado), y P06, P07, P13, P14 y P25 como ventanas en `frontend/src/components/`. P09 solo cubre el alta; P20 cubre el perfil y el cambio de contraseña, sin el segundo factor; P21 cubre 403 y 404. El 25/11 (rama `feat/rf16-rf07-rf18`) se suma **P02** (`SegundoFactorView.vue` y el paso del código en `LoginView.vue`): **26**. P22 (Exportar) quedó como botones dentro de P16, sin pantalla propia. |
| Tabla 1 | P04 «Se construye (3 segmentos)» | **Cierta** | `backend/apps/citas/panel.py` devuelve citas, ingresos y ocupación |
| Tabla 7, Segmento 1 | Total, conteo por los cuatro estados y «próxima cita» destacada que abre la agenda del día | **Cierta** | `frontend/src/components/panel/SegmentoCitas.vue`; la próxima es la primera de `siguientes` con `momento: "proxima"` (`test_las_siguientes_citas_vienen_en_orden_y_la_primera_es_la_proxima`). Además, y la tabla no lo describe: la lista de las siguientes, las citas sin registrar con su enlace y la ficha del paciente desde cada fila (el mapa de navegación sí la prevé) |
| Tabla 7, Segmento 2 | «Confirmado» suma los servicios de las citas atendidas | **No coincide** | Desde el 17/11 suma lo cobrado en las atenciones, con el mismo cálculo que el registro diario (`registro_del_dia`), para que P04 y P16 den la misma cifra; con un descuento, la definición de la tabla no cuadraba con la caja (`test_el_ingreso_confirmado_es_lo_cobrado_y_cuadra_con_el_registro_diario`). Hay que actualizar la tabla. El ticket promedio y el importe no concretado siguen; el no concretado ya no cuenta las cancelaciones que tienen cita de reemplazo (campo `Cita.reemplaza`, migración `0004_cita_reemplaza`) |
| Tabla 7, Segmento 3 | Minutos vendidos sobre los minutos del horario declarado de la sede | **No coincide** | Desde el 17/11 sobre la capacidad: el horario de la sede por cada profesional asignada, el mismo criterio que las columnas de la agenda; con dos profesionales, la definición de la tabla daba el doble de la ocupación real (`test_la_ocupacion_cuenta_la_capacidad_de_cada_profesional`). Hay que actualizar la tabla. Añade, y la tabla no lo describe, el desglose por profesional y la ocupación de los siete días siguientes |
| Tabla 7, Selector de día | Recarga los tres segmentos con una sola petición | **Cierta** | Una sola llamada a `/panel/` trae también la referencia de cada segmento (promedio de los cuatro mismos días de la semana anteriores en que la sede abrió) y los siete días siguientes; las citas de todas esas fechas salen de una consulta (`_citas_por_dia`) |
| Tabla 1 | P05 «Se construye (con filtros)» | **Cierta** | `grep -n "estado\|profesional\|servicio" backend/apps/citas/servicios.py` |
| Observaciones, Figura 3 | «La cuadrícula por hora y profesional ya estaba prevista y se mantiene junto a la vista de lista»; los huecos libres se pulsan para crear una cita | **Cierta** | `frontend/src/components/AgendaCuadricula.vue`: filas según el horario de la sede (`horario_de_la_jornada`, probado en `test_agenda_filtros.py`), una columna por profesional, y un hueco abre P06 con hora y profesional. Se alterna con la lista; no se ven las dos a la vez |
| Tabla 1 | P11 «Se construye» | **Cierta** | `frontend/src/views/RegistrarAtencionView.vue`, ruta `/citas/:citaId/atencion` |
| Tabla 10 | P11: servicio editable, monto, tabla de insumos, tres notas clínicas (diagnóstico, tratamiento, observaciones), resumen antes de confirmar | **Parcial** | Construido: el encabezado de la cita, **una** observación clínica cifrada de hasta 2000 caracteres, el monto (obligatorio, precargado y editable) y la tabla de insumos con el stock de la sede, el aviso de stock insuficiente que abre P14 y el botón deshabilitado mientras falte stock. No construido: servicio editable, las otras dos notas y el paso de resumen. |
| 4.5, Tabla 11 | El recorrido del RNF02 usa cuatro interacciones | **Parcial** | Con los insumos habituales precargados: 4 desde la cuadrícula (18/11) y 3 desde la lista (12/11). El diseño cuenta 4 porque incluye el paso de resumen (ver la fila del informe). |
| CC-14 | Cada servicio declara sus insumos habituales, que se precargan al registrar la atención (tabla `servicio_insumo`) | **Cierta** (figura como «Propuesto») | `ServicioInsumo` en `backend/apps/catalogo/models.py`, editable en P26 y precargado en P11; probado en `test_insumos_habituales.py`. Hay que pasar el cambio a «Aceptado» en el registro de cambios |
| Tablas 23 y 29 | Un servicio inactivo no se ofrece en citas nuevas; una sede inactiva no acepta citas nuevas | **Cierta** | `programar_cita` responde `servicio-inactivo` y `sede-inactiva` (`test_programar_cita.py`) |
| Tabla 24 | Duración del servicio entre 10 y 240 minutos | **Cierta** | `duracion-fuera-de-rango` en `backend/apps/catalogo/servicios.py` y `ck_servicio_duracion_en_rango` en la base (`test_api_servicios.py`) |
| Tabla 30 | Horario de atención por día; la hora de cierre debe ser posterior a la de apertura (CC-15) | **Cierta** | Se escribe con la sede (`backend/apps/sedes/servicios.py`); `horario-invalido` si el cierre no es posterior (`test_api_sedes.py`) |
| Tabla 12 | Columna Mínimo editable en línea; «mayor o igual a 0; dos decimales; solo el Administrador del centro» | **Parcial** | Editable en línea y solo por la administradora (`test_productos_y_minimo.py`), pero **entero**, no con dos decimales, igual que el stock. Hay que corregir la tabla o el modelo |
| Tabla 42 | CC-18 verificado con **ocho** pruebas | **Cierta** | En `backend/apps/citas/tests/test_agenda_filtros.py` hay 25 pruebas: 8 de filtros (líneas 60–151), 15 del panel y 2 de la cuadrícula |
| Tabla 42 | CC-19 verificado con **diez** pruebas | **Fechada** | Eran diez. El 17/11, al corregir y ampliar el panel, se añadieron cinco (capacidad por profesional; citas sin registrar frente a las en curso; cancelación reprogramada fuera del no concretado; referencia de las semanas anteriores; ocupación de los siete días siguientes) y se reescribieron dos (lo cobrado es el monto de la atención; la «próxima cita» es la primera de la lista de siguientes). Hoy son 15, en el mismo archivo (líneas 153–376) |
| Tabla 31 | Un centro suspendido no puede iniciar sesión | **Cierta** | `test_un_centro_suspendido_no_puede_iniciar_sesion` en `backend/apps/core/tests/test_api_centros.py`; la regla está en `IniciarSesion` (`backend/apps/usuarios/sesion.py`) |
| Tabla 32 | El alta del centro crea su administrador inicial y le envía un enlace para definir la contraseña (P24) | **Parcial** | El administrador se crea en la misma transacción (`crear_centro` en `backend/apps/core/servicios.py`). Sin P24, recibe una contraseña temporal que solo se muestra en la respuesta del alta y que el servidor obliga a cambiar (`test_contrasena_temporal.py`) |
| Tabla 13 | Tipos de movimiento: Entrada, Ajuste, Merma; las salidas las genera el sistema | **Cierta** | Entrada, Ajuste (al alta o a la baja) y Merma se eligen en P13; ni la merma ni el ajuste dejan el stock negativo (`test_inventario.py`). La salida no se elige (`tipo-no-elegible`): la genera la atención (`test_insumos.py`) |

La Práctica 7 registra la observación de la podóloga sobre los antecedentes
(«Antes de tocar un pie diabético necesito ver los antecedentes…») para la
**P10, ficha del paciente**, no para P11. Que P11 muestre los antecedentes en
su cabecera es una decisión del equipo, posterior a esa práctica. No hay que
presentarla como una petición registrada para P11.

## Afirmaciones que hoy no se pueden comprobar

Son promesas a futuro, no mentiras, pero conviene tenerlas a la vista porque
llegan con fecha:

- Primera entrega del **12/11/2026** con Atenciones incluidas, desplegada en
  producción y validada con la usuaria (Informe, Tabla 64). Atenciones está
  casi completo; el despliegue y la validación, no. La guía de despliegue
  (`docs/DESPLIEGUE.md`) existe pero no se ha seguido en un servidor.
- Prueba de usabilidad con ocho tareas y umbral SUS ≥ 68 (Práctica 7, 7.7).
- Calibración de la tasa hora/punto de caso de uso al cerrar la primera
  entrega (Informe, 2.7.6).
