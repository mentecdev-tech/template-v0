# Template V0: logs y auditoría, detección de secretos y dependencias

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-audit-logs-secrets-deps
- Riesgo: alto (datos personales en logs, credenciales y secretos, CI/CD y dependencias; la Fase 1 modifica `lib/auth.ts`)
- Ruta: SDD-ADVANCED (disparadores: datos personales, credenciales y secretos, infraestructura y CI/CD, dependencias críticas, autenticación)
- Fase actual: Fase 1

## Objetivo

Origen, cita verbatim del pedido del usuario (sección 4, «Seguridad de aplicación»): «Preparar las specs correspondientes para: … Logs y auditoría. Dependencias de producción y desarrollo. Detección de secretos.» Restricciones generales: «No agregar infraestructura ni dependencias innecesarias al template.» «No incorporar credenciales, bases de datos provisionadas, usuarios reales ni mecanismos de bypass de autenticación.» «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»

Para el template y sus derivados: cerrar los pendientes de tres controles, sin reabrir las specs que los originaron. Esta spec NO edita ni reabre `users-logs-hardening`, `template-v2-dependency-security`, `template-v2-dependency-security-transitive`, `security-sec-1`, `sync-3-webhooks` ni `auth-clerk-neon` (siguen firmadas). Extiende solo sus pendientes, citados por slug:

- `users-logs-hardening`: validación manual parcial (solo `fail`; `logError` y `clerkFailure` solo automatizadas), UAT-1-ADJ-01 pospuesta (el servidor de desarrollo de Next imprime los argumentos de la acción, correo incluido), y los puntos que dejó fuera de alcance (`lib/auth.ts`, `modules/account/**`, `app/error.tsx`).
- `template-v2-dependency-security` y `template-v2-dependency-security-transitive`: AC sin marcar, residuales de desarrollo `minimatch` y `deepmerge` aceptados sin excepción §8, y el job `audit` que solo cubre producción.
- `template-v0-repo-governance` (spec hermana): su `dependabot.yml` (exclusión de la major de TypeScript), la regresión del PR #1 y la decisión del PR #2 (T5, AC-13, AC-14) se referencian y no se repiten aquí.

Tres fases, cada una entregable por sí misma:

- Fase 1: logs y auditoría (código acotado y decisión sobre el rastro de auditoría).
- Fase 2: dependencias de producción y desarrollo (evidencia, residuales con excepción §8 o mitigación, cierre de AC y auditoría de todo el árbol en CI).
- Fase 3: detección de secretos (gitleaks como hook pre-commit, S13; opcional en CI).

Autorizaciones (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-audit-logs-secrets-deps.md` más la firma `.sig` del usuario autoriza la fase actual y las rutas de `## Archivos sensibles`. Esta spec no lista rutas de gobierno; no requiere `autorizo gobierno`. Esa aprobación es del mecanismo SDD y no sustituye las aprobaciones del gobierno MENTEC (sección siguiente).

## Gobierno MENTEC, rama y PR

Referencia: `mentec-governance` v0.3 (`GOVERNANCE.md`, `standards/01`, `standards/03`, `standards/04`, `standards/06`).

- **Clasificación:** se evalúa contra la columna N3 y R3. Plantilla base: N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»).
- **Roles:** las decisiones técnicas y de seguridad de esta spec (Q1 a Q7) y las excepciones son del Tech Lead; un cambio de alcance es del Project Owner (`GOVERNANCE.md` §2, §7). El usuario aprueba y firma la spec en el mecanismo SDD.
- **Rama y PR:** una fase = una tarea = una rama = un PR (`standards/01`). Ramas: Fase 1 `security/e2-05-f1-logs-auditoria`; Fase 2 `security/e2-05-f2-dependencias`; Fase 3 `security/e2-05-f3-secretos`. Título `[E2-05] Descripción` (por ejemplo `[E2-05] Fase 1: logs sin message en auth y perfil`). Cuerpo con 3 secciones: qué cambia · cómo se probó · riesgos o pendientes.
- **Revisión:** además del veredicto del agente reviewer, el PR requiere la aprobación de un reviewer humano distinto del autor (U3, B3). Quién es: Ronald, de forma excepcional bajo EXC-005 (issue #13 de `mentec-governance`, vence el 2027-01-05).
- **Evidencia:** un PASS exige comando, fecha y salida. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- **Riesgo aceptado:** todo riesgo o residual aceptado va por una excepción §8: issue con la etiqueta `excepcion` en `mentec-governance` (qué no se cumple · por qué · mitigación · hasta cuándo), evaluada y aprobada por el Tech Lead, con vencimiento. Esta spec no crea registros propios.
- **Git y acciones remotas:** ningún agente ejecuta git ni `gh` que modifique nada (commits, ramas, push, PR, repositorios o ramas desechables con commits remotos) ni acciones remotas; esos pasos están en `## Comandos exactos del usuario` y los ejecuta una persona. Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).
- **Plataforma:** Neon y Vercel son la base y el despliegue de DEMO del template (decisión del usuario del 2026-12-10). Esta spec se escribe sobre PostgreSQL genérico; los derivados N3/N4 despliegan con Docker y Dokploy sobre Proxmox, y los R3/R4 usan PostgreSQL propio en Proxmox (`standards/04`, `standards/06`). Vercel solo para N1–N2. No se migra código ahora.
- **Logs con datos personales:** el gobierno lo tiene como PROPUESTO, no vigente. RN-01 es una regla propia del template, no un control vigente del gobierno.

## Alcance y reglas

- Incluye (Fase 1): `safeLogCode` compartido en `lib/`; sustitución del registro de `message` en `lib/auth.ts` y `updateProfileFieldAction`; decisión documentada sobre rastro de auditoría; procedimiento para UAT-1-ADJ-01; plantilla de evidencia.
- Incluye (Fase 2): auditoría real del árbol completo; residuales con mitigación o excepción §8 enlazada en la evidencia; cierre de AC de las dos specs de dependencias; paso de CI que bloquea toda advisory `critical` del árbol completo.
- Incluye (Fase 3): gitleaks como hook pre-commit con binario local (S13) y su configuración con allowlist; documento de instalación y uso; verificación de solo lectura de los ajustes de GitHub (por una persona); paso opcional de gitleaks en CI; pasos de persona para las pruebas negativas.
- No incluye: implementar un rastro de auditoría (solo se decide; si se elige, va en una fase aprobada aparte); interfaz de auditoría; cambiar `users.service.ts` salvo importar `safeLogCode`; Dependabot (exclusión de TypeScript: spec hermana); dependencias npm nuevas (gitleaks es un binario local, no un paquete); acciones remotas sobre GitHub y comandos git que modifiquen (las ejecuta una persona); rotar secretos (lo hace una persona con acceso); editar `.claude/`, `docs/SETUP.md`, `docs/specs/approvals.jsonl` ni firmas.
- RN-01 (logs): ningún log del servidor incluye `message`, `detail`, `stack`, cuerpos, cabeceras, ids de Clerk, correos ni valores enviados por el usuario. Solo `code` validado, `step` y `status` (extiende `users-logs-hardening` RN-01 y RN-02 a todo el código de servidor).
- RN-02 (logs): una sola definición de `safeLogCode` y de su expresión (`/^[a-z0-9_]{1,64}$/`), en `lib/`; los módulos no importan internals de otros (`docs/SETUP.md`, sección 1, regla 5).
- RN-03 (logs): `logIdentityFailure` y `logIdentityTimeout` no cambian (`users.service.ts:234-244`); los SQLSTATE con mayúsculas se registran como `undefined` (decisión aceptada en `users-logs-hardening`).
- RN-04 (auditoría): la decisión sobre un rastro de auditoría de mutaciones privilegiadas es del Tech Lead. Si se implementa, registra solo ids internos, acción, resultado y fecha; nunca correos, nombres ni valores; es de solo anexar; no incluye interfaz.
- RN-05 (logs, honestidad): `logError` y `clerkFailure` no tienen validación manual; un PASS manual no se concede por pruebas automatizadas. Se cierra con un disparo manual seguro que hoy no existe (`docs/evidence/users-logs-hardening-uat.md:56`) o con una excepción §8 que acepte esa cobertura.
- RN-06 (dependencias): toda advisory `critical` conocida y sin mitigar bloquea (B7), sea de producción o de desarrollo, salvo excepción §8 vigente. Una advisory `high` de producción bloquea (`security-sec-1` D5, D6, sin cambios). Una `high` solo de desarrollo sigue la política que fije el Tech Lead (Q4); mientras no la fije, se registra en la evidencia y no bloquea.
- RN-07 (dependencias): toda advisory sin mitigar se mitiga o se cubre con una excepción §8 vigente; la evidencia de la fase enlaza el issue `excepcion`. No se crea un registro propio de residuales.
- RN-08 (dependencias): un AC de una spec firmada solo se marca con evidencia real ejecutada sobre el commit actual. Un AC cuyo comando depende de una referencia inexistente (por ejemplo `main` en `51c9fba`, hoy ausente del historial) se registra «NO REPRODUCIBLE» con motivo; nunca PASS. Marcar casillas lo hace el orquestador con evidencia del reviewer; los developers no editan `docs/specs/`.
- RN-09 (dependencias): un PR de dependencias se integra solo con CI verde, regresión local registrada y aprobación de un reviewer humano; una major incompatible con un peer (PR #2, TypeScript 7) no se integra mientras exista el bloqueo y figura en la evidencia con su condición de reapertura.
- RN-10 (secretos): sin credenciales, claves ni cadenas de conexión reales en el repo, en pruebas ni en evidencias. Los valores de prueba son sintéticos con formato inequívocamente falso. Fuente de secretos (S1): Bitwarden y, en despliegues Dokploy, sus variables de entorno; `.env` local fuera del repo.
- RN-11 (secretos): ningún escáner se declara eficaz sin una prueba negativa real, ejecutada por una persona: un valor sintético con formato de secreto que el control detecta. Sin ejecución real es NO EJECUTADO.
- RN-12 (secretos): el repositorio usa objetos SHA-256 (`git rev-parse HEAD` da 64 caracteres); la compatibilidad de gitleaks con ese formato es NO VERIFICADA (`standards/01`, «Estado de verificación») hasta que una persona la pruebe en un repositorio local desechable.
- RN-13: PASS solo con ejecución real: comando, entorno, fecha y salida enmascarada. Un CI verde no cierra una prueba que el CI no ejecutó.
- RN-14: el estado de los ajustes remotos de GitHub (secret scanning, push protection) lo verifica una persona con una consulta de solo lectura; ningún agente ejecuta acciones remotas.
- RN-15 (secretos, S13): la detección de secretos corre antes de cada commit con gitleaks como hook pre-commit, usando un binario local de versión fijada (Q5), sin dependencia npm. En CI es opcional (Q6).
- RN-16 (secretos, S11): si un escaneo (pre-commit, CI o historial) detecta una credencial real, una persona abre un issue `incidente` en `mentec-governance` (qué pasó · impacto · acción · quién) y la credencial se rota. El valor nunca se copia a la evidencia, al issue ni a un prompt de agente.

## Decisiones sustituidas

La Fase 1 contradice solo el siguiente punto de decisiones firmadas, que se sustituye sin editarlas (`docs/SETUP.md`, «UAT y cambios solicitados»):

- `docs/specs/auth-clerk-neon.md` D42 (l.242, y las menciones de `code` y `message` de l.509 y CA-16 de l.876): ya sustituida en cuanto a `message` para el módulo `users` por `users-logs-hardening`. Aquí se sustituye también para `lib/auth.ts` (`syncOwnIdentity`) y `updateProfileFieldAction`, que esa spec dejó fuera de alcance. Conserva su efecto: mensaje genérico al usuario y logs sin correos ni datos personales.
- Pruebas que fijan el comportamiento anterior y se ajustan: `lib/auth.test.ts:261-264` (espera `message: "duplicate key value"`).

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Tech Lead | Decidir Q1 a Q7; evaluar y aprobar excepciones §8 | Sí | `GOVERNANCE.md` §2, §7, §8; si es el autor del cambio, otra persona |
| Project Owner | Aprobar un cambio de alcance de esta spec | Sí | `GOVERNANCE.md` §7 |
| Persona del equipo | Ejecutar git y `gh`, la consulta de solo lectura de GitHub, el escaneo del historial, las pruebas negativas con repositorios o ramas desechables, abrir issues `incidente` o `excepcion`, rotar credenciales | Sí | `standards/01` («Ejecución de Git»); ningún agente |
| Reviewer humano | Aprobar el PR de cada fase | Sí | Distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13) |
| Developer (agente) | Implementar la fase aprobada | Sí | Spec aprobada y firmada |
| Developer (agente) | git o `gh` que modifique, acciones remotas, rotar secretos, usar credenciales reales | No | RN-10, RN-14, `standards/01` |
| Reviewer (agente) | Editar archivos | No | Verifica diff y evidencia |
| Orquestador | Marcar AC de las specs de dependencias | Sí | Solo con evidencia del reviewer (RN-08) |
| Cualquier agente | Declarar PASS sin ejecución real | No | RN-13 |

## Diagnóstico verificado (AS-IS, 2026-12-10, commit `c2eae70`)

Los identificadores de hallazgo usan prefijos propios (L, DP, SC) para no confundirse con los controles S1–S14 del gobierno.

### Logs y auditoría

| # | Hallazgo | Evidencia |
|---|---|---|
| L1 | Sitios de `console.*` en código de servidor: webhook `{ code, step, status }`; `users.actions.ts:43` `{ code: safeLogCode }`; `users.service.ts:95`, `:239`, `:243`; `profile.actions.ts:85` `{ code }` | `app/api/webhooks/clerk/route.ts:9`; archivos citados |
| L2 | Dos sitios registran `message` sin validar: `syncOwnIdentity` y `updateProfileFieldAction`. La política de `users-logs-hardening` no los alcanzó por estar fuera de su alcance | `lib/auth.ts:75-78`; `modules/account/actions/profile.actions.ts:45-48`; exclusión en `users-logs-hardening.md` («No incluye») |
| L3 | Una prueba fija el `message` en el log de `syncOwnIdentity` | `lib/auth.test.ts:261-264` |
| L4 | `updateProfileFieldAction` no tiene prueba a nivel de acción (ni de su log) | `modules/account/actions/profile.actions.test.ts:22-27` (solo importa las cuatro acciones de campos personalizados) |
| L5 | Hipótesis a verificar en PostgreSQL real: un error de sintaxis de tipo (por ejemplo, una fecha inválida) puede incluir el valor enviado en `message`; si es así, el log actual de `updateProfileFieldAction` expondría datos privados del perfil. No ejecutada | — |
| L6 | `app/error.tsx` registra el error completo con `console.error(error)` en el navegador | `app/error.tsx:9` |
| L7 | UAT-1-ADJ-01: el servidor de desarrollo de Next imprimió los argumentos de la acción con el correo completo; pospuesta; no se verificó en producción | `docs/evidence/users-logs-hardening-uat.md:69`, `:63`, `:89` |
| L8 | `logError` y `clerkFailure` sin validación manual; solo automatizadas | `docs/evidence/users-logs-hardening-uat.md:53-54`, `:60` |
| L9 | Los scripts de CLI imprimen el correo del argumento y `error.message` del driver (consola local del operador, no servidor) | `scripts/db-grant-superadmin.mjs:43`, `:47`, `:50`; `scripts/db-migrate.mjs:48`, `:54` |
| L10 | No hay rastro de auditoría: las mutaciones exitosas (invitar, cambiar rol, inactivar, eliminar) no se registran; solo se registra el fallo. El borrado definitivo de una fila no deja constancia. Ninguna migración crea una tabla de auditoría | `console.error` como único `console.*` de servicios (búsqueda en `lib/`, `modules/`, `app/`); `db/migrations/0001` a `0005` |

### Dependencias

| # | Hallazgo | Evidencia |
|---|---|---|
| DP1 | El job `audit` solo audita producción (`npm audit --omit=dev --audit-level=high`) | `.github/workflows/ci.yml:26-42` |
| DP2 | Dependabot agrupa `minor` y `patch` en `npm` y `github-actions`; sin `ignore` | `.github/dependabot.yml` |
| DP3 | `minimatch` (GHSA-g3hv-75wg-m249) y `deepmerge` (GHSA-gcqx-w48m-w2h4) son residuales de desarrollo por decisión del usuario sin `overrides`; hay GHSA, ruta y motivo en la evidencia, pero no una excepción §8 con vencimiento. Su severidad actual sobre el commit vigente: NO VERIFICADA (se obtiene en AC-11) | `docs/specs/template-v2-dependency-security.md:139` (decisión 1); `docs/evidence/template-v2-dependency-security.md:70-75` |
| DP4 | AC sin marcar: 13 casillas de AC y 4 de tareas en `template-v2-dependency-security.md` (l.73-89, l.132-135) y 8 de AC y 3 de tareas en `template-v2-dependency-security-transitive.md` (l.58-68, l.105-107) | `grep` de `- [ ]` sobre ambas specs |
| DP5 | Hay AC que no se pueden reproducir hoy: el historial tiene un solo commit y `main` `51c9fba` no existe; `next` está en `16.4.6` y la spec exige `16.4.5` | `git rev-list --all --count` da 1; `package.json:27`; `template-v2-dependency-security.md:57` |
| DP6 | PR #2 (TypeScript 7, bloqueado por `typescript-eslint`) y PR #1 (12 actualizaciones sin regresión registrada): estado remoto que esta spec no verifica; los cubre la spec hermana | Cita del pedido y `template-v0-repo-governance` (T5, AC-13, AC-14) |
| DP7 | Existe evidencia de `npm audit`, tests, lint y build del 2026-11-07, sobre la rama `fix/deps-security` (Next 16.4.5) y la corrección transitiva; no es sobre el commit actual y hoy no se ejecutó | `docs/evidence/template-v2-dependency-security.md:46-66`, `:129-141`, `:156` |

### Secretos

| # | Hallazgo | Evidencia |
|---|---|---|
| SC1 | `.env*` ignorado salvo `.env.example`; solo `.env.example` está versionado | `.gitignore:33-35`; `git ls-files` |
| SC2 | Búsqueda local de solo lectura (patrones de Clerk, Neon, GitHub, AWS y claves privadas, mostrando solo nombres de archivo) hecha al redactar: reportó una única coincidencia, `.env.example`, falso positivo por el marcador `USER:PASSWORD@HOST`. Sin comando exacto ni salida adjunta: NO EJECUTADO como evidencia (P9). Un escáner necesitará allowlist | Sesión de redacción |
| SC3 | El historial del repositorio es un solo commit (`c2eae70`, importación inicial); el historial de la plantilla anterior no está aquí | `git rev-list --all --count` da 1 |
| SC4 | No hay escaneo de secretos en CI (dos jobs: `checks`, `audit`) ni hooks de commit ni dependencias de ese tipo | `.github/workflows/ci.yml`; `package.json` sin `husky`, `lefthook`, `lint-staged`, `gitleaks` ni `secretlint` |
| SC5 | GitHub secret scanning y push protection figuran activos según el usuario y la spec hermana; no verificado desde el repo (REPORTADO) | `template-v0-repo-governance` (fila V0-SECRETS); RN-14 |
| SC6 | Los objetos del repositorio son SHA-256 | `git rev-parse HEAD` (64 caracteres) |

## Diseño y dependencias

Sin dependencias npm nuevas en ninguna fase. En Fase 3, gitleaks es un binario que cada persona instala en su estación con la versión fijada (Q5); no entra en `package.json`.

Fase 1:

- `lib/safeLogCode.ts` (nuevo; hoy la función vive en `modules/users/services/users.service.ts:86-90` y la usan varios módulos, de ahí que se suba a `lib/`): exporta `SAFE_LOG_CODE` y `safeLogCode`.
- `modules/users/services/users.service.ts` (existente): importa de `lib/` y re-exporta `safeLogCode` para no tocar `users.actions.ts` ni los mocks (`users.actions.test.ts:23`).
- `modules/account/actions/profile.actions.ts` (existente): `updateProfileFieldAction` registra `{ code: safeLogCode(code) }`.
- `lib/auth.ts` (existente, sensible): `logSyncError` registra solo `code` validado.
- `docs/security/audit-trail-decision.md` y `docs/evidence/template-v0-audit-logs-secrets-deps.md` (nuevos).

Contrato:

```ts
// lib/safeLogCode.ts
export const SAFE_LOG_CODE: RegExp; // /^[a-z0-9_]{1,64}$/
export function safeLogCode(code: unknown): string | undefined;
```

Opciones de rastro de auditoría (decisión pendiente, Q2):

| Opción | Qué es | Coste | Riesgos |
|---|---|---|---|
| A. Sin rastro propio | Aceptarlo con una excepción §8; apoyarse en los logs de la plataforma y en el historial de Clerk (capacidad no verificada) | Ninguno | Borrados y cambios de rol sin constancia en la app |
| B. Línea estructurada a stdout por mutación | Un helper registra `{ event, actorId, targetId, outcome }` con ids internos | Sin migración ni dependencia | La retención depende de la plataforma (Vercel en la demo, Dokploy en N3/N4; no controlada aquí); se pierde con los logs |
| C. Tabla de auditoría en PostgreSQL según R, solo anexar | Migración, `INSERT` desde los servicios, privilegios de solo inserción para el rol runtime. PostgreSQL según R: Neon en la demo (R1–R2), PostgreSQL propio en Proxmox para R3/R4 (`standards/04`) | Migración sensible; coordina con `template-v0-neon-privileges-rls` (la tabla entra en su inventario) | Escritura por mutación; retención y acceso a definir; sin interfaz |

Sugerencia del agente (no vinculante): B como mínimo viable sin infraestructura, y C solo si un derivado exige retención verificable. La decisión es del Tech Lead.

Fase 2 (docs y CI): evidencia compartida con la sección de residuales y la tabla de cierre; `.github/workflows/ci.yml` (sensible) con un paso que audita el árbol completo y bloquea toda advisory `critical` (RN-06).

Fase 3 (decisión tomada: gitleaks en pre-commit, S13):

- `.gitleaks.toml` (nuevo): configuración con allowlist limitada a los marcadores de `.env.example`, con motivo escrito.
- `scripts/hooks/pre-commit` (nuevo): hook versionado que invoca el binario local de gitleaks sobre los cambios en stage. El subcomando exacto depende de la versión fijada en Q5 y se verifica en la documentación de esa versión durante T10; el comportamiento si el binario no está instalado se decide en Q5. Lo activa cada persona en su clon (paso de persona; `.git/` no es editable por agentes).
- `docs/security/secret-scanning.md` (nuevo): instalación y versión fijada del binario, activación del hook, consulta de solo lectura de los ajustes de GitHub, escaneo del historial de la plantilla anterior, procedimiento de incidente (RN-16).
- `.github/workflows/ci.yml` (sensible, opcional según Q6): paso de gitleaks con fijación por SHA o descarga del binario con checksum.

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| `message` con datos personales llega a los logs | AC-01 a AC-03 con valores sintéticos hostiles | No se registra | Una persona revierte el commit |
| Cambio de `safeLogCode` rompe los logs de `users` | Pruebas existentes (`users.service.test.ts`, `users.actions.test.ts`) deben seguir en PASS | BLOQUEADO | Una persona revierte |
| El rastro de auditoría guarda datos personales | Revisión de RN-04 | No se implementa sin ids solamente | Retirar el campo |
| Advisory `critical` sin mitigar ni excepción | AC-11, AC-15 | Bloquea (B7, RN-06) | Mitigar o solicitar excepción §8 al Tech Lead |
| Se marca un AC por razonamiento | Reviewer (RN-13) | BLOQUEADO | Reabrir el AC como NO EJECUTADO |
| El escáner no detecta el valor sintético | AC-19 | No se declara eficaz | Ajustar configuración o versión |
| Falso positivo bloquea el commit o el CI (`.env.example`) | AC-20 | Allowlist con motivo en `.gitleaks.toml` | Ajustar la lista |
| El escaneo detecta una credencial real | gitleaks (pre-commit, CI o historial) | Detener; issue `incidente` en `mentec-governance` (S11: qué pasó · impacto · acción · quién); sin copiar el valor | Una persona con acceso rota la credencial y cierra el incidente (RN-16) |

## Criterios de aceptación

### Fase 1 (logs y auditoría)

- [ ] AC-01 (RN-01, RN-02, negativo) Dado `lib/safeLogCode.test.ts`, cuando `code` es un correo, mayúsculas (`XX000`, `X1`), vacío, de más de 64 caracteres o no cadena, entonces devuelve `undefined`; con `form_param_invalid` o `23505` lo conserva. `users.service.ts` importa y re-exporta la misma función y las pruebas existentes de `users` pasan sin cambios.
- [ ] AC-02 (RN-01, negativo) Dado `updateProfileFieldAction`, cuando el servicio lanza un error con `message`, `detail` y `stack` que contienen un correo, un valor de perfil y un id sintéticos y un `code` válido, entonces `console.error` recibe solo `{ code }` y el log serializado no contiene ninguno de esos valores; con `code` inválido, `{ code: undefined }`; el resultado devuelto sigue siendo el genérico.
- [ ] AC-03 (RN-01, negativo) Dado `syncOwnIdentity`, cuando falla la lectura de Clerk o alguna de las dos sentencias con un error cuyo `message` y `detail` llevan datos sintéticos, entonces el log es `{ code }` validado, sin `message`; la prueba de `lib/auth.test.ts:261-264` se ajusta a `{ code: "23505" }` y se añade una prueba con `code` inválido; `syncOwnIdentity` sigue sin lanzar.
- [ ] AC-04 (RN-03) Dado `logIdentityFailure`, `logIdentityTimeout` y las pruebas existentes de `users`, entonces pasan sin modificación.
- [ ] AC-05 (L6) Dado `app/error.tsx`, entonces la decisión sobre `console.error(error)` queda registrada en el documento de decisión (mantener con justificación o reemplazar por `error.digest`) y no se cambia el componente sin Q3.
- [ ] AC-06 (RN-05) Dado el documento de decisión, entonces registra que `logError` y `clerkFailure` siguen sin validación manual, cita `docs/evidence/users-logs-hardening-uat.md:56` y deja el cierre como PENDIENTE: disparo manual seguro o enlace a una excepción §8 aprobada por el Tech Lead.
- [ ] AC-07 (L7) Dado UAT-1-ADJ-01, entonces el documento define el procedimiento para verificar con `npm run build` y `npm run start` (no `dev`) si Next imprime los argumentos de una acción, con cuentas sintéticas y enmascarando el correo, y la prueba figura NO EJECUTADO hasta que una persona la ejecute.
- [ ] AC-08 (RN-04) Dado `docs/security/audit-trail-decision.md`, entonces compara las opciones A, B y C (C como PostgreSQL según R), cita L10 y deja la decisión del Tech Lead como casillas sin preseleccionar; negativo: no se crea tabla, migración ni helper de auditoría en esta fase.
- [ ] AC-09 (alcance, negativo) Dado el diff de la fase, entonces solo toca los nueve archivos del plan; no hay cambios en `app/error.tsx`, scripts, `.github/`, `.claude/`, `docs/SETUP.md` ni `package.json`.
- [ ] AC-10 (regresión) Dado `npx vitest run lib/safeLogCode.test.ts lib/auth.test.ts modules/account/actions modules/users`, `npm run lint` y `npm run build`, entonces pasan, ejecutados por el reviewer, con comando, fecha y salida en la evidencia.

### Fase 2 (dependencias; se concreta al abrir la fase)

- [ ] AC-11 (RN-13) Dado `npm audit --omit=dev` y `npm audit` ejecutados sobre el commit actual, entonces la evidencia registra el conteo por severidad, la lista de high y critical con paquete, advisory, ruta y producción o desarrollo, comando, fecha, versión de npm y salida; sin ejecución real: NO EJECUTADO.
- [ ] AC-12 (RN-06, RN-07, negativo) Dado la sección de residuales de `docs/evidence/template-v0-audit-logs-secrets-deps.md`, entonces cada advisory sin mitigar (`minimatch`, `deepmerge` y las que queden tras AC-11) figura con GHSA, severidad, paquete, ruta y producción o desarrollo, y con su mitigación o el enlace a un issue `excepcion` vigente en `mentec-governance`; negativo: una `critical` sin mitigación ni excepción figura como bloqueante (B7) y la fase no se cierra; no se crea `docs/security/dependency-residuals.md` ni otro registro propio.
- [ ] AC-13 (RN-09) Dado la evidencia, entonces incluye el PR #2 (TypeScript 7) como bloqueado con la condición de reapertura «soporte de `typescript-eslint` para TypeScript 7» y cita la evidencia de la spec hermana (`docs/evidence/template-v0-dependency-prs.md`); si esa evidencia no existe aún, figura NO EJECUTADO y no se repite la regresión aquí; el PR #1 se cita igual.
- [ ] AC-14 (RN-08, negativo) Dado cada casilla sin marcar de las dos specs de dependencias (DP4), entonces la tabla de cierre registra su comando, el resultado sobre el commit actual y su estado (PASS, FAIL, NO REPRODUCIBLE o NO EJECUTADO) con motivo; negativo: ningún AC con referencia a `main` `51c9fba` o a `fix/deps-security` figura PASS; ningún agente edita `docs/specs/`.
- [ ] AC-15 (RN-06, DP1, negativo) Dado `.github/workflows/ci.yml`, entonces existe un paso que audita el árbol completo (producción y desarrollo) y falla ante cualquier advisory `critical` (`npm audit --audit-level=critical`), visible en el resumen del job; el tratamiento de `high` solo de desarrollo (informativo o bloqueante) es el que fije Q4; una `critical` solo deja de bloquear con una excepción §8 vigente enlazada en el PR, con el mecanismo que fije Q4; `permissions` sigue en `contents: read` y el job `audit` actual (producción, `high`) no cambia de comportamiento; negativo: ningún `continue-on-error` sin excepción §8 vigente.
- [ ] AC-16 (alcance, negativo) Dado el diff de la fase, entonces no toca `package.json`, `package-lock.json`, `.github/dependabot.yml` ni `docs/specs/`.

### Fase 3 (secretos; se concreta al abrir la fase)

- [ ] AC-17 (RN-14) Dado `docs/security/secret-scanning.md`, entonces contiene la consulta de solo lectura que una persona ejecuta para ver `secret_scanning` y `secret_scanning_push_protection` y su resultado esperado, y el estado figura NO VERIFICADO hasta que esa persona registre comando, fecha y salida; ningún agente ejecuta acciones remotas.
- [ ] AC-18 (RN-12, paso de persona) Dado gitleaks en la versión fijada, cuando una persona lo ejecuta en un repositorio local desechable creado con `git init --object-format=sha256` (sin remoto ni push), entonces la evidencia registra comando, fecha y salida; si no detecta o falla con SHA-256, figura FAIL o NO VERIFICADO y el control no se declara eficaz.
- [ ] AC-19 (RN-11, negativo, paso de persona) Dado un valor sintético con formato de `whsec_` o de cadena de conexión con contraseña falsa, cuando una persona intenta hacer commit con el hook activo en el repositorio desechable de AC-18, entonces el commit se rechaza y gitleaks reporta el archivo y la regla; con `.env.example` sin cambios, el commit pasa. Si se adopta CI (Q6), la persona repite la prueba en una rama descartable propia y la borra después con autorización. Sin ejecución real: NO EJECUTADO.
- [ ] AC-20 (SC2) Dado `.gitleaks.toml`, entonces la allowlist cubre solo los marcadores de `.env.example` con motivo escrito; negativo: un `.env` real o un valor con formato de secreto fuera de esa allowlist no queda exento.
- [ ] AC-21 (RN-10, negativo) Dado el diff y la evidencia de la fase, entonces ningún valor real, solo sintéticos, y gitleaks sobre el diff solo reporta lo cubierto por la allowlist.
- [ ] AC-22 (CI, solo si Q6 lo adopta) Dado `.github/workflows/ci.yml` con el paso de gitleaks, entonces `permissions` sigue en `contents: read`, no usa `pull_request_target`, no expone secretos al paso, la acción o el binario está fijado por SHA o checksum, y los jobs existentes no cambian.
- [ ] AC-23 (SC3) Dado el historial, entonces la evidencia registra el alcance real del escaneo (un solo commit) y que el historial de la plantilla anterior lo escanea una persona con gitleaks (Q7) o figura fuera de alcance.
- [ ] AC-24 (RN-15, S13, negativo) Dado `scripts/hooks/pre-commit` y `docs/security/secret-scanning.md`, entonces el hook invoca el binario local de gitleaks sobre los cambios en stage, la versión fijada figura en el documento junto con su instalación y la activación por una persona (`git config core.hooksPath scripts/hooks`); negativo: `package.json` y `package-lock.json` no cambian y no se añaden `husky`, `lefthook`, `lint-staged` ni otra dependencia.
- [ ] AC-25 (RN-16, S11) Dado `docs/security/secret-scanning.md`, entonces describe el procedimiento ante una credencial real detectada: issue `incidente` en `mentec-governance` con qué pasó · impacto · acción · quién, rotación por una persona con acceso, y prohibición de copiar el valor a la evidencia, al issue o a un prompt de agente.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01, RN-02 | `safeLogCode` | AC-01, AC-02, AC-03 | `lib/safeLogCode.test.ts`, `profile.actions.test.ts`, `lib/auth.test.ts` |
| RN-03 | `logIdentity*` | AC-04 | Pruebas existentes |
| RN-04 | Opciones de auditoría | AC-08 | Revisión del reviewer |
| RN-05 | Evidencia UAT | AC-06, AC-07 | Revisión; manual de una persona |
| RN-06, RN-07 | Residuales con mitigación o excepción §8 | AC-11, AC-12, AC-15 | Evidencia de `npm audit`; revisión |
| RN-08 | Tabla de cierre | AC-14 | Revisión del reviewer |
| RN-09 | PR #1 y #2 en la evidencia | AC-13 | Revisión |
| RN-10 | Valores sintéticos | AC-21 | gitleaks sobre el diff |
| RN-11, RN-12 | Prueba negativa del escáner | AC-18, AC-19 | Pasos de persona en repositorio local desechable |
| RN-13 | Matriz de pruebas | todos | Evidencia con comando, fecha y salida |
| RN-14 | Consulta de solo lectura | AC-17 | Ejecutada por una persona |
| RN-15 | Hook pre-commit | AC-24, AC-20 | Revisión; pasos de persona |
| RN-16 | Procedimiento de incidente | AC-25 | Revisión del reviewer |

## Matriz de pruebas

Estados permitidos: NO EJECUTADO, PASS, FAIL. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.

| ID | Qué verifica | Comando o procedimiento | Entorno | Estado | Evidencia |
|---|---|---|---|---|---|
| P1 | Línea base de logs, acciones y auth | `npx vitest run lib/auth.test.ts modules/account/actions modules/users/actions app/api/webhooks/clerk/route.test.ts` | Local | NO EJECUTADO | Se reportó PASS en la sesión de redacción (2026-12-10) sin salida adjunta; se repite con salida en T1 |
| P2 | `safeLogCode`, perfil y `syncOwnIdentity` con valores hostiles (AC-01 a AC-04) | `npx vitest run lib/safeLogCode.test.ts lib/auth.test.ts modules/account/actions modules/users` | Local, Fase 1 | NO EJECUTADO | — |
| P3 | Hipótesis L5: el `message` de PostgreSQL incluye el valor enviado | Provocar un error de tipo en una base desechable | Base desechable | NO EJECUTADO | Sin base desechable (Q8) |
| P4 | UAT-1-ADJ-01 en modo producción (AC-07) | `npm run build`; `npm run start`; invocar una acción con cuenta sintética | Local de una persona | NO EJECUTADO | — |
| P5 | `npm audit --omit=dev` y `npm audit` (AC-11) | Comandos de «Comandos exactos del usuario» | Local, Fase 2 | NO EJECUTADO | Último registro de 2026-11-07, no vigente |
| P6 | Cierre de AC de las specs de dependencias (AC-14) | Comando propio de cada AC | Local, Fase 2 | NO EJECUTADO | — |
| P7 | Ajustes de GitHub (AC-17) | `gh api` de solo lectura | Persona | NO EJECUTADO | — |
| P8 | gitleaks con SHA-256 y valor sintético (AC-18, AC-19) | Repositorio local desechable; rama descartable si hay CI | Persona, local (y GitHub si Q6) | NO EJECUTADO | — |
| P9 | Búsqueda local de patrones de secretos (SC2) | Patrones a fijar en `docs/security/secret-scanning.md`, solo nombres de archivo | Local | NO EJECUTADO | Resultado reportado al redactar sin comando ni salida; lo sustituye gitleaks (P8) |
| P10 | Lint, build, CI | `npm run lint`; `npm run build`; CI de PR | Local y GitHub | NO EJECUTADO | CI no sustituye a P3, P4, P7 ni P8 |

## Riesgos

- Mover `safeLogCode` toca varios módulos: mitigado con re-export y pruebas existentes sin cambios (AC-01, AC-04).
- Eliminar `message` pierde diagnóstico; el usuario lo aceptó para `users` en `users-logs-hardening`; se extiende aquí (Q1 lo confirma).
- Bloquear toda `critical` del árbol completo puede bloquear PR por advisories de desarrollo sin parche: la salida es mitigar o una excepción §8 con vencimiento, no un registro propio.
- gitleaks puede no soportar SHA-256 (NO VERIFICADO en `standards/01`); por eso AC-18 antes de declararlo eficaz.
- Un hook pre-commit local se puede omitir (`--no-verify`) o no estar activado en un clon: el paso opcional en CI (Q6) y la protección de GitHub (SC5) son las capas que lo cubren.
- Marcar AC antiguos sin poder reproducirlos daría falsa seguridad: por eso «NO REPRODUCIBLE».

## Archivos sensibles

Fase 1. `lib/auth.ts` y `lib/auth.test.ts` son rutas protegidas por el hook (llevan `auth` en el nombre bajo `lib/`).

- `lib/auth.ts`
- `lib/auth.test.ts`

## Rutas sensibles por fase

Esta sección no la lee el hook (su título no es `## Archivos sensibles` y las rutas van en tabla). Al cambiar `Fase actual` se mueven las rutas de la fase abierta a `## Archivos sensibles`.

| Fase | Archivo | Cambio |
|---|---|---|
| 1 | `lib/auth.ts`, `lib/auth.test.ts` | Log de `syncOwnIdentity` sin `message` |
| 2 | `.github/workflows/ci.yml` | Paso que audita el árbol completo y bloquea `critical` (RN-06) |
| 3 | `.github/workflows/ci.yml` | Paso de gitleaks, solo si Q6 lo adopta |
| 3 | `scripts/hooks/pre-commit`, `.gitleaks.toml` | Hook pre-commit y allowlist (no protegidos por el hook; se declaran por seguridad) |

## Plan de tareas

### Fase 1
- [ ] T1 — `safeLogCode` y `SAFE_LOG_CODE` en `lib/` con su prueba; `users.service.ts` los importa y re-exporta · archivos: `lib/safeLogCode.ts`, `lib/safeLogCode.test.ts`, `modules/users/services/users.service.ts` · depende de: — · secuencial (base, archivo compartido en `lib/`)
- [ ] T2 — `updateProfileFieldAction` registra solo `code` validado, con prueba de la acción y de su log · archivos: `modules/account/actions/profile.actions.ts`, `modules/account/actions/profile.actions.test.ts` · depende de: T1 · paralelo con T3
- [ ] T3 — `logSyncError` registra solo `code` validado y se ajusta la prueba que fijaba `message` · archivos: `lib/auth.ts`, `lib/auth.test.ts` · depende de: T1 · paralelo con T2
- [ ] T4 — Documento de decisión de auditoría y logs (opciones A, B, C; `app/error.tsx`; procedimiento de UAT-1-ADJ-01; cierre de `logError`/`clerkFailure`) · archivos: `docs/security/audit-trail-decision.md` · depende de: — · paralelo
- [ ] T5 — Plantilla de evidencia de toda la spec, con todo en NO EJECUTADO · archivos: `docs/evidence/template-v0-audit-logs-secrets-deps.md` · depende de: — · paralelo

Fase 1: 5 tareas, 9 archivos, una rama y un PR (`security/e2-05-f1-logs-auditoria`). T2, T3, T4 y T5 son disjuntas; T1 va primero.

### Fase 2 (dependencias, a concretar al abrir la fase)
- [ ] T6 — Ejecutar y registrar `npm audit` completo y de producción sobre el commit actual · archivos: `docs/evidence/template-v0-audit-logs-secrets-deps.md` · depende de: Fase 1 integrada · secuencial
- [ ] T7 — Sección de residuales en la evidencia: cada advisory sin mitigar con su mitigación o el enlace a la excepción §8 (las solicita una persona; aprueba el Tech Lead) · archivos: `docs/evidence/template-v0-audit-logs-secrets-deps.md` · depende de: T6 · secuencial (mismo archivo)
- [ ] T8 — Tabla de cierre de los AC de las dos specs de dependencias (sin editar las specs) · archivos: `docs/evidence/template-v0-audit-logs-secrets-deps.md` · depende de: T7 · secuencial (mismo archivo)
- [ ] T9 — Paso de CI que audita el árbol completo y bloquea `critical` (y `high` de desarrollo según Q4) · archivos: `.github/workflows/ci.yml` · depende de: T6 · paralelo con T7 y T8 (archivos disjuntos)

Fase 2: una rama y un PR (`security/e2-05-f2-dependencias`).

### Fase 3 (secretos, a concretar al abrir la fase)
- [ ] T10 — Documento de detección de secretos: versión fijada e instalación de gitleaks, activación del hook por una persona, consulta de solo lectura de GitHub, escaneo del historial, procedimiento de incidente · archivos: `docs/security/secret-scanning.md` · depende de: Fase 2 integrada y Q5 · secuencial
- [ ] T11 — Hook pre-commit y configuración con allowlist · archivos: `scripts/hooks/pre-commit`, `.gitleaks.toml` · depende de: T10 · secuencial
- [ ] T12 — Paso de persona (no lo ejecuta un agente): pruebas de AC-18 y AC-19 en un repositorio local desechable y, si hay CI, en una rama descartable; el developer solo transcribe a la evidencia la salida que la persona entrega · archivos: `docs/evidence/template-v0-audit-logs-secrets-deps.md` · depende de: T11 · secuencial
- [ ] T13 — Paso de gitleaks en CI, solo si Q6 lo adopta · archivos: `.github/workflows/ci.yml` · depende de: T11 y Q6 · paralelo con T12 (archivos disjuntos)

Fase 3: una rama y un PR (`security/e2-05-f3-secretos`).

## Comandos exactos del usuario

Los escribe y ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía.

1. Aprobación funcional de la fase actual, en el chat (el usuario):

```
apruebo docs/specs/template-v0-audit-logs-secrets-deps.md
```

2. Firma externa, en Git Bash (no PowerShell), desde la raíz del repo:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-audit-logs-secrets-deps.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-audit-logs-secrets-deps.md.sig && echo "Firma verificada: docs/specs/template-v0-audit-logs-secrets-deps.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-audit-logs-secrets-deps.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. Verificación al iniciar y rama de la fase (`standards/01`; debe dar `0 0` y la cuenta activa de `gh` debe ser la dueña del repositorio, `mentecdev-tech`). Para Fase 2 y 3, sustituir el nombre de rama:

```bash
git rev-parse --show-toplevel
git remote -v
git branch --show-current
git fetch
git rev-list --left-right --count 'HEAD...@{upstream}'
git status -sb
gh auth status
git switch main
git pull --ff-only
git switch -c security/e2-05-f1-logs-auditoria
```

4. Commit, push y PR tras el trabajo del developer y el veredicto del agente reviewer (archivos del plan uno por uno, nunca `git add -A` ni `git add .`). El cuerpo del PR tiene 3 secciones: qué cambia · cómo se probó · riesgos o pendientes. El merge lo hace una persona después de la aprobación del reviewer humano:

```bash
git add lib/safeLogCode.ts lib/safeLogCode.test.ts modules/users/services/users.service.ts modules/account/actions/profile.actions.ts modules/account/actions/profile.actions.test.ts lib/auth.ts lib/auth.test.ts docs/security/audit-trail-decision.md docs/evidence/template-v0-audit-logs-secrets-deps.md
git commit -m "fix(logs): registrar solo code validado en auth y perfil"
git push -u origin security/e2-05-f1-logs-auditoria
gh pr create --base main --title "[E2-05] Fase 1: logs sin message en auth y perfil" --body-file <ruta-al-cuerpo-del-pr>
```

5. Auditoría de dependencias de la Fase 2 (developer o persona; no modifica el repositorio):

```bash
npm audit --omit=dev --audit-level=high
npm audit --audit-level=critical
npm audit
```

6. Verificación de solo lectura de los ajustes de secretos de GitHub (Fase 3), por una persona con su sesión de `gh`:

```bash
gh api repos/mentecdev-tech/template-v0 --jq '.security_and_analysis | {secret_scanning: .secret_scanning.status, push_protection: .secret_scanning_push_protection.status}'
```

7. Fase 3, pasos de persona: instalar gitleaks en la versión fijada (Q5) según `docs/security/secret-scanning.md`; activar el hook en su clon; prueba en un repositorio local desechable SHA-256, sin remoto (AC-18, AC-19), con el valor sintético definido en ese documento:

```bash
git config core.hooksPath scripts/hooks
d=$(mktemp -d) && git -C "$d" init --object-format=sha256 && git -C "$d" rev-parse --show-object-format
```

8. Si un escaneo detecta una credencial real (RN-16): abrir un issue `incidente` en `mentec-governance` (qué pasó · impacto · acción · quién) sin copiar el valor, y rotar la credencial.
9. `autorizo gobierno docs/specs/template-v0-audit-logs-secrets-deps.md` y `.gov.sig`: no se necesitan (sin rutas de gobierno).
10. Para las Fases 2 y 3: cambiar `Fase actual` (agente `spec`, en borrador) y repetir los pasos 1 a 4 con la rama de la fase.

## Preguntas abiertas

- Q1. (Tech Lead) ¿Se confirma extender a `lib/auth.ts` y a `updateProfileFieldAction` la política de `users-logs-hardening` (solo `code` validado, sin `message`) y la pérdida de diagnóstico que implica?
- Q2. (Tech Lead) Rastro de auditoría: opción A (con excepción §8), B o C.
- Q3. (Tech Lead) `app/error.tsx` (`console.error(error)` en el navegador): ¿se mantiene o se reemplaza por `error.digest`?
- Q4. (Tech Lead) Advisories `high` solo de desarrollo: ¿informativas o bloqueantes en CI? ¿Con qué mecanismo deja el CI de bloquear una `critical` cubierta por una excepción §8 vigente, sin un `continue-on-error` general?
- Q5. (Tech Lead) Versión de gitleaks a fijar, cómo se verifica el binario (checksum) y qué hace el hook si el binario no está instalado.
- Q6. (Tech Lead) ¿Se adopta gitleaks también en CI? Si sí, fijación por SHA de la acción o descarga del binario con checksum (coordinada con Q5 de `template-v0-repo-governance`).
- Q7. ¿Quién escanea con gitleaks el historial de la plantilla anterior y dónde se registra el resultado sin exponer secretos?
- Q8. ¿Qué base desechable se usará para la hipótesis L5 (P3)? Sin ella queda NO EJECUTADO.
- Q9. Reviewer humano: ¿quién aprueba los PR de esta spec (distinto del autor, U3)? RESUELTA 2026-12-10: Ronald, de forma excepcional bajo EXC-005 (#13 de `mentec-governance`).

## Condiciones de aceptación de release (para este tema)

1. Logs: ningún sitio de servidor registra `message`, `detail` ni datos personales (AC-01 a AC-04 en PASS con comando, fecha y salida), y la cobertura manual restante cerrada o cubierta por una excepción §8 (RN-05).
2. Auditoría: decisión escrita del Tech Lead sobre Q2; si implementa, fase aprobada aparte con pruebas.
3. Dependencias: `npm audit --omit=dev` sin high ni critical y el árbol completo sin critical sin mitigar ni excepción §8 (B7), con evidencia ejecutada sobre el commit del release; AC de las dos specs de dependencias marcados con evidencia o declarados NO REPRODUCIBLE con motivo; PR #2 registrado como bloqueado y PR #1 con regresión registrada por la spec hermana.
4. Secretos: gitleaks activo en pre-commit (S13) con prueba negativa ejecutada por una persona y compatible con SHA-256; ajustes de GitHub verificados por una persona; lo no cumplido, con excepción §8.
5. Ninguna credencial real ni dato real en el repo ni en las evidencias.
6. Ninguna prueba en PASS por razonamiento, por ausencia de errores reportados o por un CI que no la ejecutó.

## Definition of Done

Por fase: AC de la fase con evidencia (comando, fecha y salida) en el veredicto del agente reviewer; lo no ejecutado figura como NO EJECUTADO con su motivo; PR con título `[E2-05] …` y las 3 secciones, y aprobado por un reviewer humano distinto del autor (U3, B3; quién: Q9). Fase 1: diff limitado a los nueve archivos del plan. El PR de Fase 1 no puede declarar «UAT no aplicable» sin justificar que no cambia el tratamiento de datos personales: el cambio toca el registro de datos personales, y `users-logs-hardening` ya exigió gate obligatorio para algo análogo; ante duda, el gate funcional es obligatorio (`docs/SETUP.md`, «Obligatoriedad y UAT no aplicable»).
