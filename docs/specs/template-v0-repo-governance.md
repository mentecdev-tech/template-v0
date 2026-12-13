# Template V0: gobierno del repositorio y matriz de seguridad

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-repo-governance
- Riesgo: alto (seguridad, CI/CD, dependencias y configuración del repositorio)
- Ruta: SDD-ADVANCED (disparadores: seguridad, infraestructura/CI/CD, dependencias críticas)
- Fase actual: Fase 1
- Gobierno: MENTEC v0.3 (`mentec-governance`: `GOVERNANCE.md`, `standards/01`, `03`, `04`, `06`)
- Clasificación: evaluada contra la columna N3 y R3; plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»)

## Objetivo

Origen, cita verbatim del pedido del usuario:

> "Continuar con la consolidación del Template V0 como estándar tecnológico corporativo de MENTEC. El objetivo no es únicamente cerrar los pendientes del Template V2, sino establecer una base segura, escalable, reutilizable y preparada para Git 3.0 con SHA-256."

1. Auditoría histórica: "Se ha revisado el PR #23 del Template V2. Confirma el alcance de SEC-1 y sus pendientes, pero no contiene el inventario completo original. No detener el trabajo por la ausencia de ese inventario. Preservar los identificadores históricos verificables. No inventar el significado de los identificadores desconocidos. Crear una nueva matriz consolidada de seguridad para Template V0. Diferenciar controles implementados, verificados, parciales, pendientes y riesgos aceptados."
2. Gobierno del repositorio: "ruleset de main; Pull Requests obligatorios; checks y audit obligatorios; restricción de force push y eliminación de main; squash merge y eliminación automática de ramas integradas; CODEOWNERS compatible con la estructura real del equipo; SECURITY.md; Dependabot Security Updates; secret scanning y push protection; revisión de la visibilidad pública del repositorio; evaluación de fijación segura de versiones de GitHub Actions, compatible con SHA-256."

Restricciones del usuario: "no credenciales, no bases provisionadas, no usuarios reales, no bypass de autenticación; mantener scripts y documentación para que cada proyecto derivado configure sus servicios; no modificar archivos de gobierno ni cambios sensibles sin autorizaciones."

Decisión del usuario ya tomada (D1, roadmap): el repositorio pasa a PRIVADO; el cambio lo ejecuta el usuario en GitHub. Advertencia: según `GOVERNANCE.md` §10 (NO VERIFICADO), la protección de ramas y el escaneo de secretos pueden ser de pago en repositorios privados; si se pierden, S3b se sustituye por B4 verificado en auditoría (`standards/03`, S3b).

Para quién: el Tech Lead y el equipo de MENTEC que mantienen Template V0 y los proyectos derivados.

Esta spec es independiente. La auditoría y pruebas de SHA-256 / Git 3.0 (tercer punto del pedido) viven en la spec `template-v0-sha256-ready`; aquí solo se referencia por slug y ninguna tarea ni AC de esta spec depende de ella.

Autorización: `apruebo docs/specs/template-v0-repo-governance.md` más firma `.sig` autoriza la fase actual y las rutas de `## Archivos sensibles`; `autorizo gobierno ...` más `.gov.sig` autoriza `## Cambios de gobierno` (`docs/SETUP.md`, «Autorizaciones»). Esta spec no lista rutas sensibles ni de gobierno, por lo que no requiere `autorizo gobierno`.

## Alcance y reglas

- Incluye: matriz consolidada de seguridad con evidencia y columna de control del gobierno (S#); `SECURITY.md`; `.github/CODEOWNERS` (sujeto a la pregunta abierta Q1); ajustes a `.github/dependabot.yml`; fijación efectiva de las GitHub Actions de `.github/workflows/ci.yml` por SHA de commit completo con comentario de versión, más su documento de evaluación (alcance ampliado por decisión del usuario del 2026-12-13); propuesta de configuración remota del repositorio para que la ejecute una persona; evidencia de regresión del PR #1, decisión sobre el PR #2 y registro del PR #3 de prueba.
- No incluye:
  - Auditoría y pruebas SHA-256 / Git 3.0 (referencias de 40 y 64 caracteres, hooks, firmas, rendimiento, derivados): spec `template-v0-sha256-ready`.
  - Que un agente ejecute git, `gh`, push, PR o acciones remotas sobre GitHub (`gh api` de escritura, rulesets, ajustes del repo, Dependabot security updates, visibilidad, cierre o merge de PRs): los ejecuta una persona con los comandos de `## Comandos exactos del usuario`. Esta spec no las autoriza por sí misma.
  - Implementar CSP efectiva, rate limiting ni RLS: aquí se registra su decisión o su spec; la implementación va en specs aparte.
  - Implementar gitleaks (S13): aquí se registra su fila; la adopción va en `template-v0-audit-logs-secrets-deps`.
  - Corregir `README.md`:185, que afirma un ruleset `main-protection` que en template-v0 no existe: corrección en E0-05 del roadmap, no en esta spec.
  - Duplicar `security-sec-1`, `template-v2-dependency-security`, `template-v2-dependency-security-transitive` ni `users-logs-hardening`: se referencian.
  - Editar otros archivos de `.github/workflows/`, o cambiar en `ci.yml` algo distinto de las referencias `uses:` (disparadores, permisos, jobs, pasos o comandos).
  - Editar archivos de gobierno (`.claude/`, `CLAUDE.md`, `AGENTS.md`, `.mcp.json`, `docs/SETUP.md`), `docs/specs/approvals.jsonl` ni firmas `.sig`/`.gov.sig`.
  - Crear registros propios de riesgos aceptados, incidentes o revisiones de acceso: se usan los issues `excepcion`, `incidente` y `auditoria` de `mentec-governance`.
  - Credenciales, bases provisionadas, usuarios reales, bypass de autenticación, despliegues, migraciones o borrados sobre datos reales.
  - Migrar el repositorio a otro formato de objetos: SHA-256 se mantiene como nativo.
- RN-01: los identificadores históricos verificables (G1, G2, G5, T2, SEC-1, SYNC-1 y G4/G6 solo como nombre) se preservan tal cual; los no verificables (G3, G4, G6-G9, T1, T3 en adelante) no reciben significado, severidad ni estado inventados y se listan aparte como «sin descripción verificable».
- RN-02: la matriz usa exactamente cinco estados: implementado, verificado, parcial, pendiente, riesgo aceptado. «Verificado» exige evidencia de código y de prueba citadas con ruta. «Riesgo aceptado» exige una excepción del §8 de `GOVERNANCE.md` (issue `excepcion` en `mentec-governance`, aprobada por el Tech Lead, con vencimiento), citada por enlace; sin ella el estado es parcial o pendiente. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- RN-03: cada hallazgo lleva severidad y si bloquea la release. La severidad es propuesta del agente, a confirmar por el Tech Lead; no sustituye su decisión.
- RN-04: toda acción remota sobre GitHub se documenta como propuesta, con el comando o ajuste exacto y su reversión, para que la ejecute una persona; queda marcada «NO EJECUTADA por un agente».
- RN-05: toda configuración de gobierno del repositorio es verificable después con una consulta de solo lectura documentada (`gh api` GET) y su resultado esperado; la consulta la ejecuta una persona con un token *fine-grained* de solo lectura, por repositorio y con vencimiento (S4). Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).
- RN-06: no se activa «requerir revisión de code owners» en el ruleset hasta validar que `CODEOWNERS` resuelve a usuarios o equipos reales con permiso de escritura, para no bloquear los merges.
- RN-07: los PR de dependencias solo se integran con CI verde, regresión local ejecutada por una persona y aprobación de un reviewer humano. Una major de TypeScript incompatible con el peer de `typescript-eslint` no se integra (PR #2: `>=4.8.4 <6.1.0`, TS 7.0.2 falla `npm run lint`).
- RN-08: el control G2 (CSP solo Report-Only) y G1 (HSTS nunca visto en HTTPS real) bloquean la release salvo corrección en spec aparte o excepción §8 aprobada por el Tech Lead con vencimiento.
- RN-09: la compatibilidad de la fijación de Actions por SHA con un repositorio SHA-256 es una hipótesis, no un hecho: el SHA con el que se fija una acción es el del repositorio de la acción (puede ser SHA-1) y es independiente del formato del repositorio consumidor; se documenta con su modo de verificación y no se afirma sin evidencia. La verifica el CI del PR de la fase (jobs `checks` y `audit` en verde con las Actions fijadas, sobre el repositorio SHA-256); que Dependabot actualice las referencias fijadas por SHA queda NO VERIFICADO hasta su primer PR de `github-actions` tras el merge.
- RN-13: cada referencia `uses:` de `ci.yml` se fija con el SHA de commit completo (40 caracteres hexadecimales del repositorio de la acción) seguido del comentario `# vX.Y.Z` de la versión que resuelve (o `# v7` si la salida GET no permite determinarla). Los SHA los obtiene una persona con una consulta GET (`## Comandos exactos del usuario`, paso 6) y el developer los copia de esa salida; nunca se inventan ni se toman de memoria. Se fija la misma versión mayor que hoy (v7); no se actualizan versiones en esta fase.
- RN-10: el ruleset de `main` exige al menos 1 aprobación humana y no tiene bypass para integrar PRs. El bypass solo se usa para corregir el propio ruleset, lo ejecuta el Tech Lead y se registra como incidente S11 (issue `incidente` en `mentec-governance`). La aprobación del autor o de un agente no cuenta (`GOVERNANCE.md` §2, U3, B3).
- RN-11: cada fila de la matriz lleva el control del gobierno al que corresponde (S1–S14, U1–U9, B1–B8 o PG1–PG7) o «—» con la nota «sin control en el gobierno» y, si aplica, su estado en el gobierno (por ejemplo «cabeceras de seguridad: PROPUESTO»). Ningún ID `V0-*` aparece sin esa columna.
- RN-12: la revisión de accesos (colaboradores, permisos, tokens y `CODEOWNERS`) es el control S10: se registra en el dictamen de auditoría mensual (issue `auditoria` en `mentec-governance`), no en un registro propio de este repo.

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Persona ejecutora (usuario o Tech Lead) | Ejecutar `gh api`, ruleset, ajustes del repo, regresión del PR #1, consultas GET | Sí | Con los comandos de la propuesta; consultas con token de solo lectura (RN-05) |
| Usuario | Cambiar la visibilidad a privada (D1) | Sí | En GitHub, tras leer la advertencia de D1 (`GOVERNANCE.md` §10) |
| Tech Lead | Aprobar la configuración del repo, el bypass para corregir el ruleset (RN-10), excepciones §8, plazos de `SECURITY.md` | Sí | `GOVERNANCE.md` §2 y §7 |
| Reviewer humano | Aprobar el PR de la fase y los PR de dependencias | Sí | Distinto del autor (U3, B3); quién: `oztacen` (reviewer humano independiente) |
| Usuario | `apruebo` y firma SSH | Sí | Solo él; ningún agente |
| Agente `spec` | Escribir esta spec | Sí | Solo `Estado: borrador` |
| Developer | Crear los archivos de las tareas de la fase | Sí | Spec aprobada y firmada; solo sus archivos |
| Developer | `git`, `gh` (incluidos GET), push, PR, cierre o merge de PR, cambios de ajustes remotos | No | Los ejecuta una persona (RN-04, RN-05) |
| Developer | Editar las referencias `uses:` de `ci.yml` | Sí | Spec aprobada y firmada; solo con los SHA de la salida GET entregada por una persona (RN-13) |
| Developer | Editar en `ci.yml` algo distinto de `uses:`, otros workflows, `.claude/`, `docs/SETUP.md`, `approvals.jsonl`, firmas, `README.md` | No | Fuera de alcance |
| Developer | Escribir en `docs/specs/` | No | Hook del developer |
| Reviewer (agente) | Editar archivos | No | Verifica diff real, evidencia y AC; su veredicto no sustituye al reviewer humano |
| Orquestador | Marcar casillas del plan y AC | Sí | Solo marcar, con evidencia del reviewer |
| Cualquier agente | Usar credenciales reales, bases provisionadas, usuarios reales | No | Restricción del usuario |

## Diseño y dependencias

Sin código de aplicación, sin UI, sin dependencias nuevas. Todo es documentación y configuración de repositorio.

Reutilización: `.github/dependabot.yml`, `.github/PULL_REQUEST_TEMPLATE.md`, `.github/workflows/ci.yml` (solo sus referencias `uses:`), specs `security-sec-1`, `template-v2-dependency-security`, `template-v2-dependency-security-transitive`, `users-logs-hardening`, `sync-clerk-neon`, evidencias en `docs/evidence/` (por ejemplo `security-sec-1-uat.md`, `template-v2-dependency-security.md`), `docs/RELEASE-v0.1.0-PROPUESTA.md`, `next.config.ts` (cabeceras), `proxy.ts` (CSP y protección de rutas; solo lectura).

| Archivo | Origen |
|---|---|
| `docs/security/template-v0-security-matrix.md` | nuevo (no existe matriz consolidada; la carpeta agrupa docs de seguridad) |
| `SECURITY.md` | nuevo (no existe) |
| `.github/CODEOWNERS` | nuevo (no existe); depende de Q1 |
| `.github/dependabot.yml` | existente (ajustes) |
| `docs/security/actions-pinning-evaluation.md` | nuevo (evaluación, SHA resueltos y evidencia del CI) |
| `.github/workflows/ci.yml` | existente (solo las 4 referencias `uses:`) |
| `docs/security/repo-governance-proposal.md` | nuevo (propuesta para que la ejecute una persona) |
| `docs/evidence/template-v0-dependency-prs.md` | nuevo (evidencia de PR #1, #2 y #3) |

Dependencias e integraciones externas: GitHub (consultas GET ejecutadas por una persona con token de solo lectura), `npx vitest`, `npm run lint`, `npm run build`.

## Contratos y datos

Columnas de la matriz (`docs/security/template-v0-security-matrix.md`):

| Columna | Valores |
|---|---|
| ID | Histórico verificable (G1, G2, G5, T2, SEC-1, SYNC-1) o nuevo con prefijo `V0-` |
| S# (control del gobierno) | S1–S14, U1–U9, B1–B8, PG1–PG7, o «—» con «sin control en el gobierno» y su estado en el gobierno si existe (RN-11) |
| Descripción | Texto verificable en el repo; sin interpretar IDs desconocidos |
| Severidad | crítica / alta / media / baja (propuesta) |
| Estado | implementado / verificado / parcial / pendiente / riesgo aceptado |
| Evidencia código | ruta:línea |
| Evidencia pruebas | ruta de prueba o evidencia de UAT; «ninguna» si no existe |
| Riesgo residual | texto |
| Acción | siguiente paso y spec responsable |
| Bloquea release | sí / no / sí salvo excepción §8 |

Estado inicial que T1 consolida (el developer lo reconfirma contra el código antes de escribirlo):

| ID | S# | Hallazgo | Estado propuesto | Severidad propuesta | Bloquea release |
|---|---|---|---|---|---|
| G1 | — (cabeceras de seguridad: PROPUESTO en el gobierno) | Cabeceras/HSTS (`next.config.ts:6-22`); HSTS nunca visto en HTTPS real | parcial | alta | sí salvo excepción §8 |
| G2 | — (cabeceras de seguridad: PROPUESTO en el gobierno) | CSP solo Report-Only (`proxy.ts:14`, `reportOnly: true`, con `'unsafe-inline'`, sin endpoint de reportes) | parcial | alta | sí salvo excepción §8 |
| G5 | S14 | Dependencias: producción cerrada; residuales de desarrollo (minimatch, deepmerge) sin excepción §8; AC de las dos specs de dependencias sin marcar | parcial (producción: implementado) | media | no, tras marcar AC con evidencia y registrar la excepción §8 de los residuales |
| T2 | S12 | Pruebas negativas de `users` | verificado | media | no |
| V0-WH | S12 | Webhook Clerk cerrado por firma; ya existe prueba de replay por timestamp a ±400 s (`app/api/webhooks/clerk/route.test.ts:109`, verificado por lectura el 2026-12-10); falta la prueba en el borde de 300 s y no hay deduplicación por `svix-id` | implementado | alta | no; acción: prueba de borde en `template-v0-authz-api-webhooks` (W-4) |
| V0-AUTHZ | S12 | `proxy.ts` solo protege `/dashboard`; `/api/*` depende de cada handler | implementado en lo visto | alta | no; acción: `template-v0-authz-api-webhooks` (denegar por defecto obligatorio para N3/N4) |
| V0-LOG | — (logs con datos personales: PROPUESTO en el gobierno) | Logs sin PII; validación manual parcial | implementado | media | no |
| V0-RL | — (rate limiting: PROPUESTO en el gobierno) | Rate limiting: sin código ni spec aprobada | pendiente | alta | sí salvo implementación o excepción §8 (Q3) |
| V0-RLS | S12 | RLS y mínimo privilegio: migraciones 0001-0005 sin RLS ni roles | pendiente | alta | sí salvo implementación o excepción §8 (Q3) |
| V0-SECRETS | S1 | Sin escaneo de secretos en CI; GitHub secret scanning y push protection activados mientras el repo es público (con D1 pueden perderse, `GOVERNANCE.md` §10, NO VERIFICADO) | parcial | alta | no |
| V0-GITLEAKS | S13 | Detección de secretos antes de cada commit (gitleaks): no existe en el repo. Obligatoria desde N2 | pendiente | alta | sí salvo implementación o excepción §8; acción: `template-v0-audit-logs-secrets-deps` |
| V0-SECMD | — (sin control en el gobierno) | `SECURITY.md` inexistente | pendiente | media | sí |
| V0-CODEOWNERS | U3, S10 | `CODEOWNERS` inexistente; revisión de accesos sin registrar en un dictamen | pendiente | media | no |
| V0-MAIN | U2, S3b, B4 | `main` sin protección ni rulesets; merge commit/squash/rebase permitidos. `README.md`:185 afirma un ruleset `main-protection` que en template-v0 no existe (verificado con `gh api` el 2026-12-10, roadmap E0-03); corrección en E0-05 | pendiente | alta | sí |
| V0-BRANCH | — (sin control en el gobierno) | `delete_branch_on_merge=false` | pendiente | baja | no |
| V0-DEPSEC | S14 | Dependabot security updates desactivado | pendiente | media | no |
| V0-VIS | U4, S3b | Repo público; D1 decide pasarlo a privado (lo ejecuta el usuario) | pendiente | media | no, tras ejecutar D1 y verificar S3b o su sustitución por B4 |
| V0-ACT | — (sin control en el gobierno) | Actions sin fijar por SHA (`actions/checkout@v7`, `setup-node@v7`) | pendiente | media | no |
| V0-SHA256 | U9 | Repo con formato SHA-256 nativo; CI verde sobre SHA-256 (run 48479787149, PR #3 de prueba cerrado sin merge). La auditoría completa pertenece a `template-v0-sha256-ready`; aquí solo se registra su estado | parcial | media | sí hasta cerrar la spec `template-v0-sha256-ready` |
| SEC-1, SYNC-1 | según evidencia | Estado por confirmar leyendo `docs/specs/security-sec-1.md`, `docs/specs/sync-clerk-neon.md` y su evidencia; no se inventa | según evidencia | según evidencia | según evidencia |

Identificadores sin descripción verificable (tabla aparte en la matriz, sin estado ni severidad): G3, G4, G6, G7, G8, G9, T1, T3 en adelante. G4 y G6 se conservan solo como nombre de backlog.

Configuración propuesta del repositorio (documento `docs/security/repo-governance-proposal.md`; la ejecuta una persona, con aprobación del Tech Lead):

| Control | S# | Valor propuesto | Verificación de solo lectura |
|---|---|---|---|
| Ruleset de `main` | U2, U3, S3b, B3, B4 | PR obligatorio; al menos 1 aprobación humana; checks `checks` y `audit` obligatorios; sin force push; sin eliminación; rama actualizada antes de merge; sin bypass para integrar PRs (RN-10) | GET de rulesets del repo: `required_approving_review_count >= 1` y lista de bypass vacía o reservada al Tech Lead con la nota de RN-10 |
| Métodos de merge | — | Solo squash | GET del repo: `allow_squash_merge`, `allow_merge_commit`, `allow_rebase_merge` |
| Rama integrada | — | `delete_branch_on_merge=true` | GET del repo |
| Dependabot security updates | S14 | Activado | GET del repo: `security_and_analysis` |
| Secret scanning y push protection | S1 | Activados mientras el plan lo permita; tras D1, verificar si siguen disponibles en privado (NO VERIFICADO) | GET del repo: `security_and_analysis` |
| Revisión requerida | U3 | Número de aprobaciones según Q1 (mínimo 1; con un solo humano además del autor, el autor no puede aprobar su PR) | GET de rulesets |
| Visibilidad | U4, S3b | Privada (D1); la cambia el usuario. Si tras el cambio la protección de ramas o el escaneo de secretos dejan de estar disponibles, S3b se sustituye por B4 verificado en auditoría y S13 (gitleaks local) queda como único control de secretos antes del push | GET del repo: `visibility` = `private`; repetir los GET de rulesets y `security_and_analysis` y registrar qué se perdió |
| Revisión de accesos | S10 | Colaboradores, permisos, tokens y `CODEOWNERS` revisados cada mes y registrados en el dictamen (issue `auditoria`) | GET de colaboradores del repo, ejecutado por una persona; el resultado va al dictamen |

## No funcionales

- Privacidad: ninguna evidencia incluye secretos, tokens, cookies, URLs con credenciales ni datos personales sin enmascarar (`docs/SETUP.md`, «Seguridad de DEV Beta y minimización de datos»).
- Evidencia: un PASS exige comando, fecha y salida; Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- Idioma: documentación en español; nombres de archivos en inglés.

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| Ruleset mal configurado bloquea todos los merges | El PR no puede integrarse con checks verdes | El Tech Lead usa el bypass solo para corregir el ruleset, nunca para integrar un PR, y lo registra como incidente S11 (RN-10) | Ajustar el ruleset (reversión documentada en la propuesta) |
| Alguien integra un PR por bypass o sin aprobación humana | GET de rulesets y del PR (`reviews`) en la auditoría semanal | B3: bloqueante; incidente S11 | Revertir el merge por PR revisado |
| `CODEOWNERS` con handle inexistente y code-owner review requerida | GitHub marca error de sintaxis o PR sin revisor posible | RN-06: no activar la revisión de code owners hasta validar | Revertir `CODEOWNERS` o corregir handles |
| Pasar a privado desactiva la protección de ramas o el escaneo de secretos | GET posterior a D1 (tabla de configuración) | S3b se sustituye por B4 verificado en auditoría; gitleaks (S13) pasa a ser el control de secretos | Evaluar plan de pago (decisión del Tech Lead, `standards/03`) |
| Ignorar la major de TypeScript en Dependabot oculta una actualización necesaria | Revisión semestral y matriz | La ignorancia se limita a major y se documenta con la condición de reapertura (soporte de `typescript-eslint`) | Revertir el bloque `ignore` de `dependabot.yml` |
| Actualización de PR #1 rompe la app (next, Clerk, axios) | Regresión local ejecutada por una persona: `npm run lint`, `npx vitest run`, `npm run build` | No se integra; se registra en la evidencia | Una persona cierra el PR o se divide en grupos |
| La fijación por SHA rompe CI (SHA erróneo, inexistente o de otra versión) | CI del PR de la fase en rojo; AC-19 coteja cada SHA con la salida GET | No se integra el PR; se corrige el SHA con una nueva salida GET | Revertir las líneas `uses:` a `@v7` (un commit) |
| Dependabot deja de actualizar las Actions fijadas por SHA | Ausencia de PR de `github-actions` en la revisión semestral | Se registra como hallazgo en la matriz | Actualizar a mano con nueva salida GET, o volver a tags por decisión del Tech Lead |
| Evidencia expone secretos o datos personales | Revisión del reviewer | Se retira y se enmascara antes de cerrar | Reescribir la evidencia; si fue publicada, incidente S11 y rotación del secreto (Tech Lead) |

## Criterios de aceptación

Todos pertenecen a la Fase 1. La numeración se conserva; los AC añadidos llevan número nuevo al final (AC-18; AC-19 por la ampliación de T3 del 2026-12-13).

- [ ] AC-01 (RN-01, RN-02, RN-11) Dado `docs/security/template-v0-security-matrix.md`, cuando se lee, entonces contiene las diez columnas definidas (incluida S#) y cada fila usa solo uno de los cinco estados (implementado, verificado, parcial, pendiente, riesgo aceptado).
- [ ] AC-02 (RN-01, negativo) Dado la matriz, cuando se buscan G3, G4, G6, G7, G8, G9, T1 y T3 en adelante, entonces aparecen solo en la tabla «sin descripción verificable», sin descripción, severidad ni estado, y G4/G6 solo como nombre de backlog; G1, G2, G5, T2, SEC-1 y SYNC-1 conservan su ID.
- [ ] AC-03 (RN-02, negativo) Dado una fila en estado «verificado», entonces cita ruta de código y ruta de prueba o evidencia existentes; una fila sin ambas no está en «verificado», y una fila «riesgo aceptado» cita el enlace al issue `excepcion` de `mentec-governance` aprobado por el Tech Lead, con vencimiento, o no existe.
- [ ] AC-04 (RN-03, RN-08) Dado cada fila, entonces tiene severidad propuesta y «bloquea release»; G1 y G2 figuran como bloqueantes «salvo excepción §8».
- [ ] AC-05 (RN-01) Dado el estado inicial de la tabla de `## Contratos y datos`, cuando el developer lo coteja con `next.config.ts`, `proxy.ts`, migraciones 0001-0005, `app/api/webhooks/clerk/route.test.ts`, `docs/specs/security-sec-1.md` y `docs/specs/sync-clerk-neon.md`, entonces cada fila coincide con el código o se corrige en la matriz con la evidencia (ruta:línea); V0-WH cita la prueba de ±400 s existente; SEC-1 y SYNC-1 toman su estado de la evidencia y no de suposiciones.
- [ ] AC-06 (alcance, negativo) Dado la matriz, entonces CSP efectiva, rate limiting, RLS y gitleaks figuran con su spec responsable o con la excepción §8 que los acepta, o con «decisión pendiente (Q3)» si sigue abierta, y no hay duplicación del contenido de `security-sec-1`, `template-v2-dependency-security*` ni `users-logs-hardening` (solo referencias).
- [ ] AC-07 (RN-04) Dado `SECURITY.md`, entonces describe cómo reportar una vulnerabilidad (canal indicado en Q2), versiones soportadas, plazos de respuesta confirmados por el Tech Lead, y no contiene credenciales, correos personales no autorizados ni promesas no confirmadas.
- [ ] AC-08 (RN-06, negativo) Dado `.github/CODEOWNERS`, si Q1 está respondida, entonces cada handle corresponde a un usuario o equipo indicado en la respuesta de Q1 y cubre al menos `.claude/`, `.github/`, `docs/SETUP.md`, `CLAUDE.md`, `AGENTS.md`, `proxy.ts` y `migrations`/`db` según la estructura real; si Q1 no está respondida, `CODEOWNERS` no se crea y la tarea figura NO EJECUTADO con ese motivo; nunca se inventan handles.
- [ ] AC-09 (RN-07) Dado `.github/dependabot.yml`, entonces conserva los ecosistemas npm y github-actions y añade la exclusión de la major de TypeScript con comentario que cita la causa (peer de `typescript-eslint` vía `eslint-config-next`); el YAML es válido y no cambia otros ajustes sin justificarlos.
- [ ] AC-10 (RN-09, RN-13) Dado `docs/security/actions-pinning-evaluation.md`, entonces compara fijación por tag frente a SHA de commit, enumera las acciones de `ci.yml`, registra la salida GET con la que una persona resolvió cada SHA (comando, fecha, salida y quién la ejecutó), registra la compatibilidad SHA-256 como hipótesis hasta que el CI del PR de la fase la confirme (run, fecha y resultado de `checks` y `audit`), y deja como NO VERIFICADO el comportamiento de Dependabot sobre referencias fijadas por SHA.
- [ ] AC-11 (RN-04, RN-05, RN-10, RN-12) Dado `docs/security/repo-governance-proposal.md`, entonces cubre cada control de la tabla de configuración propuesta (incluidos al menos 1 aprobación humana, sin bypass para merge, visibilidad privada con la advertencia de D1 y la revisión de accesos S10 en el dictamen) con el cambio exacto, su reversión y su verificación de solo lectura, y cada acción figura «NO EJECUTADA por un agente».
- [ ] AC-12 (RN-04, negativo) Dado el diff y la evidencia de la fase, entonces no hay ninguna ejecución de `git`, `gh api` (lectura o escritura), cierre o merge de PR ni cambio de ajustes remotos atribuida a un agente; cada salida de GitHub registra quién la ejecutó (verificación del reviewer sobre el diff y las evidencias).
- [ ] AC-13 (RN-07) Dado `docs/evidence/template-v0-dependency-prs.md`, entonces registra para el PR #1 el resultado local de `npm run lint`, `npx vitest run` y `npm run build`, ejecutados por una persona sobre la rama del PR, con comando, fecha y salida, y la revisión de notas de seguridad de next, `@clerk/nextjs` y axios con su fuente; para el PR #2 el fallo de `npm run lint` («typescript-eslint does not support TS 7.0»), la decisión propuesta (no integrar, ignorar la major) y que la acción sobre el PR la ejecuta una persona; y para el PR #3 que es un PR de prueba (CI verde sobre SHA-256, run 48479787149) cerrado sin merge, sin acción pendiente.
- [ ] AC-14 (RN-04, negativo) Dado el PR #1, cuando la regresión local falla en cualquier comando, entonces la evidencia lo marca como no integrable con el comando y el error, y no se propone integrarlo.
- [ ] AC-15 (alcance, negativo) Dado el diff de la fase, entonces solo toca los ocho archivos listados; en `.github/workflows/` solo cambian las líneas `uses:` de `ci.yml`; no hay cambios en otros workflows, `.claude/`, `CLAUDE.md`, `AGENTS.md`, `docs/SETUP.md`, `README.md`, `docs/specs/approvals.jsonl`, firmas, código de `app/`, `modules/`, `lib/` ni migraciones.
- [ ] AC-16 (RN-02, privacidad) Dado todos los documentos de la fase, entonces no incluyen secretos, tokens, cookies ni URLs con credenciales; los identificadores de run, PR y commit sí se permiten.
- [ ] AC-17 (alcance, negativo) Dado el diff de la fase, entonces no contiene scripts ni documentos de auditoría SHA-256 / Git 3.0 (`scripts/git-sha256/`, pruebas de referencias de 40/64 caracteres, rendimiento): pertenecen a `template-v0-sha256-ready`.
- [ ] AC-18 (RN-11, negativo) Dado la matriz, entonces cada fila tiene un valor en la columna S# (control del gobierno o «—» con «sin control en el gobierno»), existe la fila V0-GITLEAKS con S13 en estado pendiente, marcada «obligatoria desde N2» y con acción en `template-v0-audit-logs-secrets-deps`, y V0-WH no afirma que falte la prueba de replay por timestamp.
- [ ] AC-19 (RN-13, negativo) Dado el diff de `.github/workflows/ci.yml`, entonces solo cambian las cuatro líneas `uses:`; cada una referencia `actions/checkout` o `actions/setup-node` con un SHA de 40 caracteres hexadecimales idéntico al de la salida GET registrada en AC-10, seguido del comentario de versión de RN-13; ninguna conserva `@v7` ni otra etiqueta; disparadores, `permissions`, `concurrency`, `persist-credentials`, pasos y comandos quedan iguales; y el CI del PR de la fase está en verde en `checks` y `audit`.

## Condiciones de aceptación de la release Template V0

La release se propone solo si se cumplen todas; cada una se verifica contra la matriz y la evidencia. «Excepción §8» significa issue `excepcion` en `mentec-governance`, aprobado por el Tech Lead, con vencimiento.

1. Ningún control con severidad crítica en estado distinto de implementado, verificado o riesgo aceptado con excepción §8.
2. G1 (cabeceras/HSTS) en verificado, con HSTS visto en un HTTPS real, o excepción §8.
3. G2 (CSP) efectiva y verificada, o excepción §8; Report-Only con `'unsafe-inline'` no basta sin ella.
4. Dependencias de producción sin vulnerabilidades altas o críticas conocidas (`npm audit` en CI, job `audit` verde); residuales de desarrollo con excepción §8; AC de las specs de dependencias marcados con evidencia.
5. `main` protegido por ruleset con PR obligatorio, al menos 1 aprobación humana, sin bypass para merge, checks `checks` y `audit` obligatorios, sin force push ni eliminación, merge solo squash y eliminación automática de ramas (ejecutado por una persona y verificado con consulta de solo lectura). Si el plan no lo permite en privado, S3b se sustituye por B4 verificado en auditoría.
6. `SECURITY.md` publicado; `CODEOWNERS` coherente con el equipo real (o decisión escrita del Tech Lead de no usarlo).
7. Secret scanning y push protection activados mientras estén disponibles; Dependabot security updates activado; gitleaks (S13) implementado o con excepción §8.
8. Rate limiting y RLS: implementados y verificados en su spec, o excepción §8; sin ella, bloquean.
9. Matriz consolidada sin filas «pendiente» de severidad alta sin dueño ni spec.
10. Veredicto de la spec `template-v0-sha256-ready` (referencia por slug): ningún ítem en FAIL abierto de severidad alta. Es condición de la release, no precondición de esta spec.
11. Visibilidad privada (D1) ejecutada por el usuario y verificada con consulta de solo lectura, con el registro de qué funciones se perdieron.
12. Ninguna credencial, base provisionada ni dato real en el repo ni en las evidencias; cada derivado dispone de scripts y documentación para configurar sus propios servicios.
13. CI (`checks` y `audit`) verde sobre el commit de la release en SHA-256.
14. Revisión de accesos (S10) registrada en el dictamen de auditoría del template.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01 | Matriz (columnas, estado inicial, IDs sin descripción) | AC-01, AC-02, AC-05 | Revisión del reviewer sobre `docs/security/template-v0-security-matrix.md` |
| RN-02 | Matriz; estados | AC-01, AC-03, AC-16 | Revisión del reviewer; existencia de las rutas y enlaces citados |
| RN-03 | Matriz; severidad y bloqueo | AC-04 | Revisión del reviewer |
| RN-04 | Propuesta de configuración | AC-07, AC-11, AC-12, AC-14 | Revisión del reviewer sobre el diff y las evidencias |
| RN-05 | Verificación de solo lectura | AC-11, AC-12 | Revisión del reviewer sobre `docs/security/repo-governance-proposal.md` |
| RN-06 | `CODEOWNERS` | AC-08 | Revisión del reviewer |
| RN-07 | `dependabot.yml`; evidencia de PRs | AC-09, AC-13, AC-14 | Validación del YAML; regresión del PR #1 ejecutada por una persona |
| RN-08 | Condiciones de release | AC-04 | Revisión del reviewer |
| RN-09 | Evaluación de fijación de Actions | AC-10 | Revisión del reviewer sobre `docs/security/actions-pinning-evaluation.md` |
| RN-13 | Referencias `uses:` de `ci.yml` | AC-19 | Diff de `ci.yml` cotejado con la salida GET; CI del PR de la fase en verde |
| RN-10 | Ruleset | AC-11 | Revisión del reviewer; GET de rulesets tras la ejecución |
| RN-11 | Columna S# y fila S13 | AC-01, AC-18 | Revisión del reviewer |
| RN-12 | Revisión de accesos (S10) | AC-11 | Revisión del reviewer |
| Alcance | Independencia de `template-v0-sha256-ready` | AC-15, AC-17 | Revisión del diff real |

## Matriz de pruebas

| Cambio | Unit | Integración | E2E / manual | Seguridad | Migración / rollback |
|---|---|---|---|---|---|
| Matriz y documentos | No (sin código) | No | Lectura del reviewer contra el código citado | Obligatoria: sin secretos en documentos (AC-16); controles críticos con AC negativo (AC-02, AC-03, AC-12, AC-15, AC-18) | Revertir commit |
| `dependabot.yml`, `SECURITY.md`, `CODEOWNERS` | No | Validación de sintaxis del YAML; `CODEOWNERS` validado por GitHub tras el merge (consulta de una persona) | Consulta de solo lectura de una persona | RN-06 | Revertir commit |
| Fijación de Actions en `ci.yml` | No | CI del PR de la fase (`checks` y `audit`) con las Actions fijadas | Cotejo de cada SHA con la salida GET (AC-19) | AC-19 negativo: nada fuera de `uses:` cambia | Revertir las líneas `uses:` a `@v7` |
| Regresión del PR #1 | Sí, `npx vitest run` (persona, sobre la rama del PR) | `npm run build` (persona) | Smoke local de `/dashboard` solo con cuentas y datos de prueba aislados, si el Tech Lead lo habilita | Notas de seguridad de next, `@clerk/nextjs`, axios | Cerrar o no integrar el PR |

## Gobierno afectado

Esta sección no la lee el hook. La spec no modifica archivos de gobierno, por lo que `## Cambios de gobierno` se omite y no se requiere `autorizo gobierno`. Sí toca una ruta sensible, listada en `## Archivos sensibles`, que autoriza `apruebo` más la firma `.sig`.

| Archivo | Uso | Edición |
|---|---|---|
| `.github/workflows/ci.yml` | Fijación de Actions por SHA (T3) | Sí: solo las cuatro líneas `uses:` (RN-13, AC-19) |

## Archivos sensibles

- `.github/workflows/ci.yml`

## Rama y PR

La Fase 1 es una tarea del roadmap (`docs/ROADMAP-template-v0.md`, E2-02): una fase = una tarea = una rama = un PR (`standards/01`). T1–T5 son subtareas dentro de ese PR. Si la tarea se carga en Linear con otro identificador, ese identificador reemplaza a `E2-02-F1` en la rama y el título.

- Rama: `security/e2-02-f1-repo-governance`, desde `main` actualizada.
- Título: `[E2-02-F1] Matriz de seguridad, SECURITY.md, Dependabot y propuesta de gobierno del repositorio`.
- Cuerpo en 3 secciones: **qué cambia** (los ocho archivos) · **cómo se probó** (regresión del PR #1 y consultas GET: comando, fecha, salida y quién ejecutó; lo no ejecutado como NO EJECUTADO con motivo) · **riesgos o pendientes** (acciones remotas por ejecutar, preguntas abiertas, excepciones §8 solicitadas, advertencia de D1).
- Merge solo con aprobación de un reviewer humano distinto del autor (U3, B3) y CI en verde. El veredicto del agente reviewer no sustituye esa aprobación.

## Plan de tareas

### Fase 1
- [ ] T1 — Matriz consolidada de seguridad Template V0: columnas con S#, estados, evidencia con ruta:línea, fila S13 (gitleaks), tabla de IDs sin descripción verificable, referencias a specs existentes, spec responsable o excepción §8 para CSP, rate limiting, RLS y gitleaks · archivos: `docs/security/template-v0-security-matrix.md` · depende de: — · secuencial (base)
- [ ] T2 — `SECURITY.md` y ajustes de `dependabot.yml` (exclusión de la major de TypeScript); `CODEOWNERS` solo si Q1 está respondida · archivos: `SECURITY.md`, `.github/CODEOWNERS`, `.github/dependabot.yml` · depende de: T1 · paralelo
- [ ] T3 — Fijación de las GitHub Actions de `ci.yml` por SHA de commit con comentario de versión, a partir de la salida GET entregada por una persona, y documento de evaluación con esa salida, la hipótesis SHA-256 y su verificación por el CI del PR · archivos: `.github/workflows/ci.yml`, `docs/security/actions-pinning-evaluation.md` · depende de: T1 · paralelo
- [ ] T4 — Propuesta de configuración del repositorio para que la ejecute una persona (ruleset con al menos 1 aprobación humana y sin bypass para merge, squash-only, delete branch on merge, Dependabot security updates, secret scanning/push protection, visibilidad privada con advertencia, revisión de accesos S10), con reversión y verificación de solo lectura · archivos: `docs/security/repo-governance-proposal.md` · depende de: T1 · paralelo
- [ ] T5 — Registro de la regresión del PR #1 (ejecutada por una persona), decisión sobre el PR #2, registro del PR #3 y actualización final de las filas de la matriz con lo producido por T2 a T4 · archivos: `docs/evidence/template-v0-dependency-prs.md`, `docs/security/template-v0-security-matrix.md` · depende de: T2, T3, T4 · secuencial

Fase 1: 5 subtareas, 8 archivos, una rama y un PR. T2, T3 y T4 son disjuntas y paralelas tras T1; T5 cierra en secuencia y es la única, junto con T1, que toca la matriz.

## Comandos exactos del usuario

Los ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía; el agente los prepara y lee la salida que la persona le entrega.

1. Aprobación funcional de la fase actual, en el chat:

```
apruebo docs/specs/template-v0-repo-governance.md
```

2. Firma externa: en Git Bash (no PowerShell), desde la raíz del repo, el comando exacto que imprime el hook tras `apruebo`. Forma, para esta spec:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-repo-governance.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-repo-governance.md.sig && echo "Firma verificada: docs/specs/template-v0-repo-governance.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-repo-governance.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. `autorizo gobierno docs/specs/template-v0-repo-governance.md` y su firma `.gov.sig`: no se necesitan (sin rutas de gobierno). La ruta sensible `.github/workflows/ci.yml` queda autorizada por los pasos 1 y 2.

4. Rama de la fase, tras verificar `0 0` (U7):

```bash
git switch main && git pull --ff-only && git switch -c security/e2-02-f1-repo-governance
```

5. Regresión del PR #1, en un worktree o checkout aparte, con la salida completa entregada al developer:

```bash
gh pr checkout 1 && npm ci && npm run lint; echo "lint exit=$?"; npx vitest run; echo "vitest exit=$?"; npm run build; echo "build exit=$?"
```

6. Consultas GET de verificación, con un token *fine-grained* de solo lectura (S4):

```bash
gh api repos/mentecdev-tech/template-v0 --jq '{visibility, allow_squash_merge, allow_merge_commit, allow_rebase_merge, delete_branch_on_merge, security_and_analysis}'
gh api repos/mentecdev-tech/template-v0/rulesets
gh api repos/mentecdev-tech/template-v0/collaborators --jq '.[] | [.login, .role_name]'
```

   Resolución de los SHA para T3 (repositorios públicos de las acciones; la salida completa se entrega al developer):

```bash
gh api repos/actions/checkout/commits/v7 --jq .sha; gh api repos/actions/checkout/git/matching-refs/tags/v7. --jq '.[].ref'
gh api repos/actions/setup-node/commits/v7 --jq .sha; gh api repos/actions/setup-node/git/matching-refs/tags/v7. --jq '.[].ref'
```

   El primer comando de cada línea da el SHA al que apunta `v7`; el segundo lista las etiquetas `v7.x.y`, para elegir en el comentario la que apunta al mismo SHA (si no se puede determinar, el comentario es `# v7`).

7. Acciones remotas sobre GitHub (ruleset, ajustes del repo, Dependabot security updates, cierre o merge de PR #1 y #2): las ejecuta una persona con aprobación del Tech Lead, desde la interfaz de GitHub o con los cambios exactos de `docs/security/repo-governance-proposal.md`. El cambio de visibilidad a privada (D1) lo ejecuta el usuario. Cada una se verifica después con las consultas del paso 6.

8. Commit, push y PR de la fase, con los archivos listados uno por uno (nunca `git add -A` ni `git add .`):

```bash
git add docs/security/template-v0-security-matrix.md SECURITY.md .github/dependabot.yml docs/security/actions-pinning-evaluation.md docs/security/repo-governance-proposal.md docs/evidence/template-v0-dependency-prs.md .github/workflows/ci.yml
git commit -m "docs(security): add template-v0 security matrix and repo governance proposal"
git push -u origin security/e2-02-f1-repo-governance
gh pr create --base main --title "[E2-02-F1] Matriz de seguridad, SECURITY.md, Dependabot y propuesta de gobierno del repositorio" --body-file <archivo con qué cambia · cómo se probó · riesgos o pendientes>
```

   Si Q1 se respondió y se creó `.github/CODEOWNERS`, se añade a `git add`.

## Preguntas abiertas

- Q1. Estructura real del equipo para `CODEOWNERS` (D5): handles de usuarios o equipos de GitHub, responsables por área (`.claude/` y gobierno, `.github/`, seguridad y migraciones, app) y cuántos humanos pueden aprobar (condiciona el número de revisiones requeridas del ruleset, mínimo 1). Sin respuesta, `CODEOWNERS` no se crea.
- Q2. Canal de reporte de vulnerabilidades para `SECURITY.md` (D6): reporte privado de vulnerabilidades de GitHub o un correo corporativo; y los plazos de respuesta, confirmados por el Tech Lead.
- Q3. CSP efectiva (G2), rate limiting, RLS y gitleaks: ¿se implementan en sus specs antes de la release o se solicita una excepción §8 para alguno? Mientras no haya decisión figuran como bloqueantes.
- Q4. Resuelta por D1: el repositorio pasa a privado (lo ejecuta el usuario). Queda por verificar, tras el cambio, qué funciones de GitHub se pierden (`GOVERNANCE.md` §10, NO VERIFICADO).
- Q5. Política de fijación de Actions: PROPUESTA DEL USUARIO 2026-12-13: fijar por SHA de commit (posible SHA-1 del repo de la acción) manteniendo Dependabot para actualizarlas; se implementa en T3. La confirma el Tech Lead; si la rechaza, T3 vuelve a ser solo evaluación y `ci.yml` sale de `## Archivos sensibles`.
- Q6. Resuelta por la regla del gobierno: los residuales de desarrollo (minimatch, deepmerge) se aceptan solo con una excepción §8 (issue `excepcion` en `mentec-governance`, aprobada por el Tech Lead, con vencimiento). Queda pendiente quién la solicita.
- Q7. Reviewer humano: ¿quién aprueba el PR de esta fase y los PR de dependencias (distinto del autor, U3)? RESUELTA 2026-12-10: `oztacen`, reviewer humano independiente (EXC-005 cerrada el 2026-12-10).

## Definition of Done

AC de la fase con evidencia en el veredicto del agente reviewer y PR aprobado por un reviewer humano distinto del autor (U3, B3); quién: `oztacen` (reviewer humano independiente). Lo no ejecutado de la matriz de pruebas figura como NO EJECUTADO con su motivo; un PASS exige comando, fecha y salida (Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.). Diff limitado a los ocho archivos de la lista (en `ci.yml`, solo las líneas `uses:`; AC-19), sin ejecuciones de `git`, `gh` ni acciones remotas por agentes (AC-12, AC-15), y propuesta de configuración lista para que la ejecute una persona. Rama y PR según `## Rama y PR`. El PR puede declarar «UAT no aplicable» solo si cumple `docs/SETUP.md` («Obligatoriedad y UAT no aplicable»): no cambia comportamiento funcional visible de la aplicación; ante duda, el gate funcional es obligatorio.
