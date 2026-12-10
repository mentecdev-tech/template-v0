# Template V0: rate limiting reutilizable

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-rate-limiting
- Riesgo: alto (un limitador mal calibrado bloquea usuarios legítimos o eventos válidos de Clerk; una opción con almacenamiento propio añade una tabla y escrituras por petición)
- Ruta: SDD-ADVANCED (disparadores: autorización y permisos, webhooks, esquema de base de datos y migraciones si se elige almacenamiento propio, infraestructura)
- Fase actual: Fase 1
- Gobierno: MENTEC v0.3 (`mentec-governance`: `GOVERNANCE.md`, `standards/01`, `03`, `04`, `06`). Rate limiting figura como PROPUESTO en el gobierno, no como control vigente
- Clasificación: evaluada contra la columna N3 y R3; plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»)

## Objetivo

Origen, cita verbatim del pedido del usuario (sección 4, «Seguridad de aplicación»): «Preparar las specs correspondientes para: … Rate limiting reutilizable. …» Restricciones generales: «No agregar infraestructura ni dependencias innecesarias al template.» «No incorporar credenciales, bases de datos provisionadas, usuarios reales ni mecanismos de bypass de autenticación.» «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»

Para el Tech Lead del Template V0: hoy no existe ningún límite de tasa. Esta spec evalúa las opciones que no añaden infraestructura innecesaria (límite en el proxy de entrada del despliegue frente a módulo propio con el almacenamiento ya existente), con sus tradeoffs, y deja la decisión al Tech Lead. Solo después de esa decisión se implementa.

Plataforma (decisión del usuario, 2026-12-10): Neon queda como base de demo del template; esta spec se escribe sobre PostgreSQL genérico. Los derivados N3/N4 despliegan con Docker y Dokploy sobre Proxmox y los R3/R4 usan PostgreSQL propio en Proxmox (`standards/04`, `standards/06`); Vercel solo aplica a derivados N1–N2. No se migra código ahora.

Relación con otras specs (citadas por slug, sin duplicarlas): el inventario de rutas y acciones con su guard vive en `template-v0-authz-api-webhooks` y es la fuente de las superficies de esta spec; `template-v0-csp-hsts` RN-05 exige rate limit si se crea un endpoint de reportes; `template-v0-neon-privileges-rls` fija los privilegios que necesitaría una tabla de contadores; `sync-3-webhooks` (AC-07, AC-10) define la idempotencia y los reintentos del webhook que un limitador no debe romper.

Dos fases:

- Fase 1: evaluación y decisión (documentos, sin código ni cambios de base de datos).
- Fase 2: implementación de la opción elegida en Q1 (esquema; se concreta y reaprueba al abrir la fase).

Autorizaciones (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-rate-limiting.md` más firma `.sig` autoriza la fase actual y las rutas de `## Archivos sensibles`. La Fase 1 no lista rutas sensibles ni de gobierno, así que no requiere `autorizo gobierno`.

## Alcance y reglas

- Incluye (Fase 1): inventario de superficies con su coste y su política propuesta o excepción escrita; comparación de opciones; contrato propuesto del módulo reutilizable; procedimiento de verificación; plantilla de evidencia.
- Incluye (Fase 2, esquema): la opción elegida, integración en las superficies del inventario y sus pruebas.
- No incluye: Redis, KV u otro servicio externo y cualquier dependencia nueva, salvo ADR aprobado por el Tech Lead (RN-01); Cloudflare u otro proveedor fuera del stack sin ADR (`standards/06`); WAF, bot protection o CAPTCHA; límites de Clerk sobre sign-in/sign-up (se evalúan, no se implementan); cambios en `.github/`, `.claude/`, `docs/SETUP.md`; despliegues; migraciones aplicadas en bases reales; migrar el template de Neon o de Vercel; que un agente ejecute git, `gh`, push, PR, ráfagas o peticiones a un despliegue (RN-12).
- RN-01: sin infraestructura ni dependencias nuevas por defecto. Una opción que las requiera, o que salga del stack de `standards/06`, solo se elige con un ADR en el repositorio (`standards/04`, «Arquitectura») aprobado por el Tech Lead que cite este RN.
- RN-02: una sola interfaz reutilizable, `checkRateLimit(policy, key)`, y políticas declarativas por superficie. Cada superficie del inventario tiene una política o una excepción escrita con motivo. Una superficie nueva no queda fuera por omisión: lo verifica la prueba de completitud de AC-10.
- RN-03: cada política declara `onStoreError: "allow" | "deny"` y cuenta con una prueba por valor. Ninguna política deja la app inaccesible por la caída de su almacenamiento sin decisión escrita del Tech Lead.
- RN-04: la clave de límite no contiene datos personales en claro: `actor.id` (UUID interno) para acciones autenticadas y un hash de IP para anónimas. Nunca el correo. El log del limitador lleva solo `code` y nombre de política (coherente con `users-logs-hardening` RN-01).
- RN-05: la IP solo se usa si se verifica qué cabecera sobrescribe el proxy de entrada del despliegue. Sin esa verificación el límite por IP se declara no confiable (falsificable) y no se presenta como protección.
- RN-06: el límite se evalúa después de autenticar (acciones: por actor) y antes del trabajo costoso (base de datos, Clerk, correo). No sustituye a la autorización ni cambia su orden (`users.actions.ts:33-39`). Sobre el contrato: `ActionResult` no cambia de forma (`{ ok: true } | { ok: false; error: string }`); las rutas responden 429 con `Retry-After`.
- RN-07: el limitador no puede rechazar entregas válidas de Svix dentro de su cadencia normal de reintentos ni cambiar la respuesta ante firma inválida (`route.ts:20-22`); el calendario real de reintentos no se ha medido (`sync-3-webhooks.md:283`), así que el límite del webhook se calibra con ese dato o se mantiene holgado.
- RN-08: las pruebas de integración contra base solo se ejecutan en un PostgreSQL local o desechable (por ejemplo, un contenedor), nunca en una base compartida (la Neon de demo del template o la base de un derivado); sin ella quedan NO EJECUTADO.
- RN-09: la spec no asume la opción: la elige el Tech Lead (Q1), con ADR si aplica RN-01.
- RN-10: PASS solo con ejecución real: comando, entorno, fecha y salida adjuntos. Un CI verde no prueba un límite de plataforma ni una ráfaga real. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- RN-11: las opciones se evalúan por naturaleza del derivado: para N3/N4, el proxy de entrada de Dokploy sobre Proxmox; Vercel solo para N1–N2. Toda capacidad de un proxy o plataforma que no tenga fuente citada figura NO VERIFICADO (AC-03).
- RN-12: git, `gh`, push, PR, ráfagas y peticiones a un despliegue los ejecuta una persona; el agente prepara los comandos y lee la salida (`standards/01`, «Ejecución de Git»). Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Tech Lead | Elegir opción (Q1), aprobar ADR si aplica RN-01, configurar reglas del proxy de entrada | Sí | Con credenciales individuales (S9); en producción solo él (S7); ningún agente accede |
| Persona ejecutora (usuario o Tech Lead) | Ejecutar ráfagas y comprobaciones en desarrollo o UAT; git y `gh` | Sí | RN-12; nunca en producción |
| Reviewer humano | Aprobar el PR de cada fase | Sí | Distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13) |
| Developer | Implementar la opción elegida | Sí | Spec reaprobada para Fase 2 |
| Developer | Crear servicios externos, usar credenciales, desplegar, ejecutar git, `gh` o ráfagas | No | RN-01, RN-12 |
| Reviewer (agente) | Editar archivos | No | Verifica diff y evidencia; su veredicto no sustituye al reviewer humano |
| Cualquier agente | Declarar PASS de una ráfaga no ejecutada | No | RN-10 |

## Diagnóstico verificado (AS-IS, 2026-12-10, commit `c2eae70`)

| # | Hallazgo | Evidencia | Estado |
|---|---|---|---|
| R1 | No existe ningún rate limiting ni límite por IP | Búsqueda sin resultados de `rate.?limit`, `x-forwarded`, `x-real-ip`, `throttle`, `429` en `app/`, `lib/`, `modules/`, `proxy.ts`, `next.config.ts`, `scripts/` (excluidos los tests) | Pendiente |
| R2 | Webhook público: cualquier cliente puede enviar POST; la firma se comprueba antes de tocar la base | `app/api/webhooks/clerk/route.ts:13-22`; el matcher del proxy cubre `/(api\|trpc)` (`proxy.ts:34`) | Superficie anónima |
| R3 | 8 server actions de usuarios; invitar y reenviar disparan correos de Clerk y recuperar/sesiones llaman a la API de Clerk | `modules/users/actions/users.actions.ts:77-122`; `modules/users/services/users.service.ts` | Superficie autenticada con coste externo |
| R4 | 5 server actions de perfil escriben en la base | `modules/account/actions/profile.actions.ts:27-108` | Superficie autenticada con escritura |
| R5 | Cada render de `/dashboard/*` consulta la base y, en el primer acceso, a Clerk | `lib/auth.ts:20-26`, `:33`, `:53-72`; `app/dashboard/layout.tsx:11` | Superficie autenticada de lectura |
| R6 | Sign-in y sign-up son componentes de Clerk; sus límites son del proveedor y no están verificados aquí | `app/sign-in/[[...sign-in]]/page.tsx`, `app/sign-up/[[...sign-up]]/page.tsx` | NO VERIFICADO |
| R7 | En el template (demo), el cliente de base es el de Neon por HTTP, sin estado compartido entre instancias. Un derivado R3/R4 usa PostgreSQL propio en Proxmox con su propio driver: ninguna opción supone el cliente HTTP de Neon | `lib/db.ts:14-24` | Condiciona las opciones |
| R8 | Almacenamiento disponible sin infra nueva: el PostgreSQL del derivado según su R (Neon para R1–R2, PostgreSQL propio en Proxmox para R3–R4; Neon de demo en el template). Dependencias de runtime: ninguna de caché o cola | `package.json` (dependencias de producción); `standards/04`, «Datos» | Condiciona RN-01 |
| R9 | El consumo del rate limit de Clerk nunca se midió | `docs/specs/sync-3-webhooks.md:283` | NO EJECUTADO |
| R10 | `README.md` prevé «configurar Vercel/Cloudflare por entorno» en cada derivado. Para N3/N4 contradice `standards/06` (Docker y Dokploy; Cloudflare requiere ADR); la corrección del README va en E0-05, no en esta spec | `README.md:91` | Desalineado con el gobierno |
| R11 | `standards/04` declara que hoy no se usan réplicas | `standards/04`, «Arquitectura» | Condiciona O2 |

## Opciones evaluadas (decisión pendiente, Q1)

| Opción | Aplica a | Infra y dependencias nuevas | Cubre anónimo (webhook, sign-in) | Consistencia | Coste por petición | Testabilidad local | Riesgos |
|---|---|---|---|---|---|---|---|
| O1a Límite en el proxy de entrada del despliegue (Dokploy sobre Proxmox) | Derivados N3/N4 | Ninguna en el repo; configuración del proxy de entrada del derivado. Qué proxy usa Dokploy y si ofrece límite de tasa por ruta: NO VERIFICADO (sin fuente citada) | Sí, antes de llegar a la app (si la capacidad existe) | Sí, en una sola entrada | Ninguno en la app | No: solo con ráfaga real sobre desarrollo o UAT | No vive en el repo; cada derivado debe configurarlo y no hay CI que lo compruebe; cabecera de IP real NO VERIFICADO (RN-05) |
| O1b Límite en la plataforma Vercel | Solo derivados N1–N2 | Ninguna en el repo; depende del plan del derivado (NO VERIFICADO) | Sí | Sí (la plataforma lo gestiona) | Ninguno en la app | No: solo con ráfaga real sobre preview | Igual que O1a; no aplica a N3/N4 |
| O1c Cloudflare delante del despliegue | Cualquiera, solo con ADR | Servicio fuera del stack (`standards/06`): requiere ADR aprobado por el Tech Lead (RN-01) | Sí | Sí | Ninguno en la app | No | Proveedor adicional; datos de tráfico en un tercero |
| O2 Módulo propio en memoria (`Map` por proceso) | Cualquiera; útil en N3/N4 con una réplica | Ninguna | Parcial | En un contenedor persistente (Docker/Dokploy) el `Map` no se pierde por arranque en frío, pero es por réplica y por proceso, y se vacía en cada reinicio o redespliegue; hoy no se usan réplicas (R11), así que con una réplica es consistente entre reinicios. En Vercel (N1–N2) es por instancia y se pierde con el arranque en frío. Número de procesos por contenedor: NO VERIFICADO | Despreciable | Sí, unit | Se pierde al redesplegar; deja de ser global si se añaden réplicas (requeriría ADR); no protege del flood anónimo antes de la app |
| O3 Módulo propio sobre el PostgreSQL del derivado según su R (tabla de contadores, sentencia atómica `insert … on conflict … returning`) | Cualquiera | Una tabla y migración; sin dependencias | No conviene: un flood anónimo trasladaría la carga a la base | Sí (estado único, sobrevive a reinicios y a réplicas) | +1 consulta y escritura por petición limitada; latencia según el driver y la red del derivado (no se supone el cliente HTTP de Neon) | Unit con mock; integración solo en base desechable | Crecimiento y limpieza de ventanas; ráfaga doble en el borde de ventana fija; requiere privilegios del rol runtime |
| O4 Servicio externo (Redis, KV) | Cualquiera, solo con ADR | Servicio y dependencia | Sí | Sí | Baja | Difícil | Choca con RN-01 salvo ADR aprobado por el Tech Lead |
| H Híbrido: O1a (N3/N4) u O1b (N1–N2) para anónimo (webhook, API, sign-in) más O3 u O2 solo para acciones autenticadas por `actor.id` | Cualquiera | Ninguna con O2; una tabla con O3; sin dependencias | Sí (O1a/O1b) | Sí con O3; con O2, por réplica | +1 consulta solo en acciones autenticadas (O3) | Mixta | Dos mecanismos que documentar; depende de Q2 y de la verificación de O1a |

Sugerencia del agente (no vinculante): H, porque un flood anónimo no debería llegar a la base, las acciones autenticadas ya tienen un id estable y no añade dependencias. Para la parte autenticada, O3 si el derivado prevé reinicios frecuentes o réplicas; O2 si opera con una réplica y acepta que el contador se vacíe al redesplegar. Si el proxy de entrada del derivado no ofrece límite verificable, queda O3 u O2 acotada a acciones y el webhook sin límite propio, con la excepción escrita correspondiente.

## Contratos y datos (propuesta, Fase 1; se implementa en Fase 2)

```ts
// lib/rate-limit.ts (propuesto)
export type RateLimitPolicy = {
  name: string; // p. ej. "users:invite"
  limit: number; // peticiones por ventana
  windowSeconds: number;
  onStoreError: "allow" | "deny";
};
export const RATE_LIMIT_POLICIES: Record<string, RateLimitPolicy>; // clave = name
export type RateLimitResult = { allowed: boolean; remaining: number; resetAt: Date };
export function checkRateLimit(policy: RateLimitPolicy, key: string): Promise<RateLimitResult>;

// Fase 2: campo nuevo en el registro de completitud de app/route-guards.test.ts
// (creado por template-v0-authz-api-webhooks), obligatorio para kind "action" y "route"
type RateLimitEntry = { policy: keyof typeof RATE_LIMIT_POLICIES } | { exception: string };
// GuardEntry & { rateLimit?: RateLimitEntry }
```

Valores iniciales propuestos, no medidos y a confirmar en Q4: invitar y reenviar 10 por hora por actor; el resto de mutaciones 60 por minuto por actor; sesiones 30 por minuto por actor; webhook 300 por minuto por IP verificada.

Si se elige O3 (Fase 2): tabla `rate_limit_counters(key text, window_start timestamptz, count int, primary key (key, window_start))`, sentencia única `insert … on conflict (key, window_start) do update set count = rate_limit_counters.count + 1 returning count`, limpieza oportunista de ventanas vencidas, migración aditiva reversible y privilegios mínimos definidos en `template-v0-neon-privileges-rls`. SQL estándar de PostgreSQL, sin funciones propias de Neon.

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| Límite demasiado bajo bloquea a un admin legítimo | Prueba de ráfaga normal; reportes de usuarios | Ajustar la política, no desactivar el módulo | Revertir el valor |
| Almacenamiento caído | Prueba de `onStoreError` (AC-08) | Se aplica el valor declarado por la política | Restaurar la base; sin pérdida de datos de negocio |
| Redespliegue vacía los contadores (O2) | Documentado en la opción | Se acepta como límite del método | Elegir O3 si no es aceptable |
| IP falsificable (cabecera no confiable) | Verificación de RN-05 | No se publicita protección por IP | Documentar o apoyarse en O1a/O1b |
| El limitador rechaza un evento válido de Svix | AC-09 | Política holgada; el webhook mantiene idempotencia (`sync-3-webhooks` AC-07) | Subir el límite |
| Tabla de contadores crece sin limpieza (O3) | Revisión de limpieza (AC-12) | Limpieza oportunista y prueba | Borrado manual en base desechable; en producción, solo el Tech Lead (S7) |
| Un agente declara PASS sin ráfaga real o sin salida | Reviewer (RN-10) | BLOQUEADO | Reescribir como NO EJECUTADO |

## Criterios de aceptación

### Fase 1

- [ ] AC-01 (RN-02) Dado `docs/security/rate-limiting-decision.md`, cuando se coteja con el inventario de `template-v0-authz-api-webhooks`, entonces lista cada superficie (la ruta de webhook, las 13 server actions, las 5 páginas de `/dashboard` y su layout, sign-in y sign-up) con momento (anónima o autenticada), coste (base de datos, Clerk, correo) y política propuesta o excepción escrita. Negativo: una superficie sin política ni excepción es FAIL.
- [ ] AC-02 (RN-01, RN-09, RN-11) Dado el documento, entonces compara al menos O1a, O1b, O1c, O2, O3, O4 y el híbrido con las columnas de la tabla de opciones, indica a qué naturaleza aplica cada una (O1a para N3/N4, O1b solo para N1–N2) y deja «decisión del Tech Lead» sin elegir. Negativo: ninguna opción con infraestructura o dependencia nueva, ni fuera del stack, se recomienda sin citar el ADR de RN-01.
- [ ] AC-03 (RN-05, RN-11, negativo) Dado el documento, entonces toda afirmación sobre capacidades del proxy de entrada o de la plataforma (Dokploy, Vercel, Cloudflare: proxy usado, planes, límites, cabecera de IP) cita documentación con URL y fecha de consulta o figura NO VERIFICADO; no hay afirmaciones sin fuente.
- [ ] AC-04 (RN-03, RN-06) Dado el contrato propuesto, entonces define `RateLimitPolicy`, `RATE_LIMIT_POLICIES`, `checkRateLimit`, el campo `rateLimit` del registro de completitud, la respuesta 429 con `Retry-After`, el mensaje de las acciones sin cambiar `ActionResult`, y la lista de pruebas de Fase 2.
- [ ] AC-05 (RN-07) Dado el webhook, entonces el documento fija una política o la excepción escrita y declara que el calendario de reintentos de Svix no está medido (R9).
- [ ] AC-06 (RN-10, RN-12) Dado `docs/evidence/template-v0-rate-limiting.md`, entonces contiene los comandos exactos de la ráfaga (sección «Comandos exactos del usuario») con todos los resultados en NO EJECUTADO; ninguna fila en PASS sin comando, entorno, fecha, salida y quién ejecutó.
- [ ] AC-07 (alcance, negativo) Dado el diff de la fase, entonces solo toca los dos documentos del plan; no hay código, migraciones, `package.json`, `.github/`, `.claude/`, `README.md` ni `docs/SETUP.md`.

### Fase 2 (esquema; se concreta al abrir la fase según Q1)

- [ ] AC-08 (RN-03, negativo) Dado un actor que supera el límite de una acción, cuando llama de nuevo, entonces recibe `{ ok: false, error }` sin llamar al servicio ni a `revalidatePath`; con otro actor la acción sigue funcionando (la clave es `actor.id`); y con el almacenamiento caído se cumple `onStoreError` en ambos valores.
- [ ] AC-09 (RN-07, negativo) Dado el webhook bajo su límite, entonces una firma válida da 200 y una inválida 400 como hoy; sobre el límite da 429 con `Retry-After`.
- [ ] AC-10 (RN-02, negativo) Dado `app/route-guards.test.ts` (registro de `template-v0-authz-api-webhooks`, que esta spec amplía y no duplica) con el campo `rateLimit` en cada `GuardEntry` de `kind` `"action"` o `"route"`, cuando se ejecuta `npx vitest run app/route-guards.test.ts`, entonces pasa solo si cada una de esas entradas tiene `rateLimit.policy` igual a una clave existente de `RATE_LIMIT_POLICIES` (`lib/rate-limit.ts`) o `rateLimit.exception` con texto no vacío; con una lista sintética que incluye una entrada sin `rateLimit`, o con una `policy` inexistente, la función de comparación la reporta (la prueba no crea archivos).
- [ ] AC-11 (RN-04) Dado el log del limitador, entonces solo lleva `code` y nombre de política; la clave, la IP y el correo no aparecen (prueba con valores sintéticos).
- [ ] AC-12 (RN-08, solo O3) Dado un PostgreSQL local o desechable, entonces la migración se aplica, una segunda ejecución da `SKIP` y el down documentado la revierte; la limpieza de ventanas está probada. Sin base desechable: NO EJECUTADO con motivo.
- [ ] AC-13 (RN-10, RN-11, RN-12, solo O1a u O1b) Dado un entorno de desarrollo o UAT del derivado (Dokploy para N3/N4; preview de Vercel solo para N1–N2), cuando una persona ejecuta la ráfaga, entonces el proxy o la plataforma responde 429 pasado el umbral; sin ráfaga real con comando, fecha y salida, el resultado es NO EJECUTADO.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01 | Opciones | AC-02 | Revisión del reviewer |
| RN-02 | Inventario | AC-01, AC-10 | Revisión; prueba de completitud (Fase 2) |
| RN-03 | `onStoreError` | AC-04, AC-08 | `lib/rate-limit.test.ts` (Fase 2) |
| RN-04 | Clave y log | AC-11 | Unit (Fase 2) |
| RN-05 | Cabecera de IP | AC-03 | Revisión del reviewer |
| RN-06 | Orden y contrato | AC-04, AC-08 | Unit de acciones (Fase 2) |
| RN-07 | Webhook | AC-05, AC-09 | `route.test.ts` (Fase 2) |
| RN-08 | Base desechable | AC-12 | Manual con base desechable |
| RN-09 | Decisión | AC-02 | Revisión |
| RN-10 | Evidencia | AC-06, AC-13 | Ráfaga real |
| RN-11 | Plataforma por naturaleza | AC-02, AC-03, AC-13 | Revisión del reviewer |
| RN-12 | Ejecución por personas | AC-06, AC-13 | Campo «quién ejecutó» de la evidencia |

## Matriz de pruebas

Estados permitidos: NO EJECUTADO, PASS, FAIL. Un PASS exige comando, fecha y salida. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.

| ID | Qué verifica | Comando o procedimiento | Entorno | Estado | Evidencia |
|---|---|---|---|---|---|
| P1 | Línea base de acciones y webhook | `npx vitest run app/api/webhooks/clerk/route.test.ts modules/users/actions modules/account/actions` | Local | NO EJECUTADO (se reportó PASS el 2026-12-10 junto con otras pruebas, sin salida adjunta) | Pendiente: comando, fecha y salida; no prueba rate limiting |
| P2 | Unit del módulo y completitud (AC-08 a AC-11) | `npx vitest run lib/rate-limit.test.ts app/route-guards.test.ts` | Local, Fase 2 | NO EJECUTADO | — |
| P3 | Ráfaga real (AC-13) | Comando de «Comandos exactos del usuario», ejecutado por una persona | Desarrollo o UAT: Dokploy (N3/N4) o preview de Vercel (N1–N2) | NO EJECUTADO | — |
| P4 | Migración y limpieza (AC-12) | `npm run db:migrate` dos veces y down manual | PostgreSQL local o desechable | NO EJECUTADO | Sin base desechable disponible |
| P5 | Webhook bajo límite con firma real | `npx vitest run app/api/webhooks/clerk/route.test.ts` ampliado | Local, Fase 2 | NO EJECUTADO | — |
| P6 | Lint, build, CI | `npm run lint`; `npm run build`; CI de PR | Local y GitHub | NO EJECUTADO | CI no sustituye a P3 |

## Riesgos

- Elegir O2 como si fuera protección global daría falsa seguridad: es por réplica y se vacía al redesplegar (RN-02, RN-05).
- Con O3 un atacante autenticado puede generar escrituras; el límite por actor lo acota, pero un flood anónimo nunca debe llegar al almacenamiento.
- Los números propuestos no están medidos: pueden bloquear flujos legítimos.
- O1a depende de capacidades del proxy de entrada de Dokploy que hoy figuran NO VERIFICADO; O1b depende del plan de Vercel, también NO VERIFICADO.

## Rutas sensibles por fase

Esta sección no la lee el hook. Fase 1 no modifica rutas sensibles ni de gobierno, por lo que `## Archivos sensibles` se omite. Al abrir la Fase 2 se mueven las que apliquen.

| Fase | Archivo | Condición |
|---|---|---|
| 2 | `db/migrations/0006_rate_limit_counters.sql` | Solo O3 o híbrido con O3 |
| 2 | `modules/users/actions/users.actions.ts`, `modules/account/actions/profile.actions.ts`, `app/api/webhooks/clerk/route.ts` | Integración del limitador (no protegidas por el hook; riesgo de autorización y webhook) |
| 2 | `lib/rate-limit.ts`, `lib/rate-limit.test.ts` | Nuevo módulo |
| 2 | `app/route-guards.test.ts` | Campo `rateLimit` (AC-10); requiere la Fase 1 de `template-v0-authz-api-webhooks` integrada |

## Rama y PR

Cada fase es una tarea del roadmap (`docs/ROADMAP-template-v0.md`, E2-04): una fase = una tarea = una rama = un PR (`standards/01`). T1–T5 son subtareas dentro del PR de su fase. Si la tarea se carga en Linear con otro identificador, ese identificador reemplaza a `E2-04-F1`/`E2-04-F2`.

| Fase | Rama | Título del PR |
|---|---|---|
| 1 | `docs/e2-04-f1-rate-limiting-decision` | `[E2-04-F1] Evaluación de opciones de rate limiting` |
| 2 | `feat/e2-04-f2-rate-limiting` | `[E2-04-F2] Rate limiting reutilizable` |

- La rama nace de `main` actualizada después del merge de la anterior.
- Cuerpo del PR en 3 secciones: **qué cambia** · **cómo se probó** (comando, fecha y salida; ráfagas con quién ejecutó o NO EJECUTADO) · **riesgos o pendientes** (decisión Q1, ADR si aplica, NO VERIFICADO de plataforma).
- Merge solo con aprobación de un reviewer humano distinto del autor (U3, B3) y CI en verde. El veredicto del agente reviewer no sustituye esa aprobación.

## Plan de tareas

### Fase 1
- [ ] T1 — Documento de evaluación: inventario con política o excepción por superficie, opciones por naturaleza con tradeoffs, contrato propuesto, valores iniciales, fuentes o NO VERIFICADO · archivos: `docs/security/rate-limiting-decision.md` · depende de: — · secuencial
- [ ] T2 — Plantilla de evidencia con los comandos de ráfaga y todo en NO EJECUTADO · archivos: `docs/evidence/template-v0-rate-limiting.md` · depende de: — · paralelo (archivos disjuntos de T1)

Fase 1: 2 subtareas, 2 archivos, una rama y un PR. Sin cambios de código.

### Fase 2 (esquema, a concretar al abrir la fase)
- [ ] T3 — Módulo reutilizable, registro de políticas y campo `rateLimit` en la prueba de completitud · archivos: `lib/rate-limit.ts`, `lib/rate-limit.test.ts`, `app/route-guards.test.ts` · depende de: Fase 1 cerrada, Q1 y la Fase 1 de `template-v0-authz-api-webhooks` integrada · secuencial (base)
- [ ] T4 — Migración de contadores (solo O3 o híbrido con O3) · archivos: `db/migrations/0006_rate_limit_counters.sql` · depende de: T3 · secuencial
- [ ] T5 — Integración en acciones y webhook con pruebas negativas · archivos: `modules/users/actions/users.actions.ts`, `modules/users/actions/users.actions.test.ts`, `modules/account/actions/profile.actions.ts`, `modules/account/actions/profile.actions.test.ts`, `app/api/webhooks/clerk/route.ts`, `app/api/webhooks/clerk/route.test.ts` · depende de: T3 · secuencial

## Comandos exactos del usuario

Los ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía; el agente los prepara y lee la salida que la persona le entrega.

1. Aprobación funcional de la fase actual, en el chat:

```
apruebo docs/specs/template-v0-rate-limiting.md
```

2. Firma externa, en Git Bash (no PowerShell), desde la raíz del repo:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-rate-limiting.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-rate-limiting.md.sig && echo "Firma verificada: docs/specs/template-v0-rate-limiting.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-rate-limiting.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. Rama de la fase, tras verificar `0 0` (U7):

```bash
git switch main && git pull --ff-only && git switch -c docs/e2-04-f1-rate-limiting-decision
```

4. Ráfaga de comprobación (Fase 2, opción O1a u O1b), ejecutada por una persona sobre desarrollo o UAT del derivado (Dokploy para N3/N4; preview de Vercel solo para N1–N2) y nunca sobre producción; el umbral `N` lo fija la política elegida:

```bash
date -u +%FT%TZ; for i in $(seq 1 N); do curl -s -o /dev/null -w '%{http_code}\n' -X POST https://<HOST>/api/webhooks/clerk; done | sort | uniq -c
```

5. `autorizo gobierno docs/specs/template-v0-rate-limiting.md` y `.gov.sig`: no se necesitan (sin rutas de gobierno).

6. Commit, push y PR de la fase, con los archivos listados uno por uno (nunca `git add -A` ni `git add .`):

```bash
git add docs/security/rate-limiting-decision.md docs/evidence/template-v0-rate-limiting.md
git commit -m "docs(security): evaluate rate limiting options for template-v0"
git push -u origin docs/e2-04-f1-rate-limiting-decision
gh pr create --base main --title "[E2-04-F1] Evaluación de opciones de rate limiting" --body-file <archivo con qué cambia · cómo se probó · riesgos o pendientes>
```

7. Para la Fase 2: cambiar `Fase actual` (agente `spec`, en borrador), repetir los pasos 1, 2, 3 y 6 con la rama y el título de la Fase 2.

## Preguntas abiertas

- Q1. Opción: O1a, O1b, O1c (con ADR), O2, O3, O4 (con ADR), híbrido, o ausencia de rate limiting con excepción §8 para la release. Decisión del Tech Lead.
- Q2. ¿Cómo se configura un límite de tasa en el proxy de entrada de Dokploy de los derivados N3/N4, con qué fuente, y quién lo configura (Tech Lead, S7/S9)? Hoy NO VERIFICADO; condiciona O1a y el híbrido.
- Q3. Modo de fallo por defecto (`allow` o `deny`) para mutaciones, webhook y lecturas.
- Q4. Confirmar o corregir los valores iniciales propuestos.
- Q5. ¿Qué cabecera de IP confiable sobrescribe el proxy de entrada de Dokploy (y Vercel en N1–N2)? Hasta verificarlo no hay límite por IP.
- Q6. ¿Habrá un PostgreSQL local o desechable para probar O3 (RN-08)? Si no, AC-12 queda NO EJECUTADO.
- Q7. Reviewer humano: ¿quién aprueba el PR de cada fase (distinto del autor, U3)? RESUELTA 2026-12-10: Ronald, de forma excepcional bajo EXC-005 (#13 de `mentec-governance`, vence el 2027-01-05).

## Condiciones de aceptación de release (para este tema)

1. Decisión del Tech Lead sobre Q1, con ADR si aplica RN-01.
2. Opción elegida implementada y verificada (Fase 2, AC-08 a AC-13 en PASS con comando, fecha y salida) o ausencia de rate limiting aceptada como excepción del §8 (issue `excepcion` en `mentec-governance`, aprobada por el Tech Lead, con vencimiento).
3. Inventario de superficies sin huecos (AC-01, AC-10).
4. Ninguna dependencia ni infraestructura nueva sin ADR aprobado por el Tech Lead.
5. Ninguna prueba en PASS por razonamiento, por CI o sin comando, fecha y salida.

## Definition of Done

AC de la fase con evidencia en el veredicto del agente reviewer y PR aprobado por un reviewer humano distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13). Lo no ejecutado figura como NO EJECUTADO con su motivo; un PASS exige comando, fecha y salida (Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.). Git, `gh` y las ráfagas los ejecutó una persona (RN-12). Rama y PR según `## Rama y PR`. Fase 1: diff limitado a los dos documentos. Fase 2: diff limitado a los archivos de su plan. El PR de Fase 2 no declara «UAT no aplicable» si altera el comportamiento observable de acciones o del webhook (`docs/SETUP.md`, «Obligatoriedad y UAT no aplicable»).
