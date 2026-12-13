# Roadmap Template V0

- Estado: PROPUESTO (pendiente de aprobación del Tech Lead)
- Fecha: 2026-12-10
- Alcance: consolidar `mentecdev-tech/template-v0` como plantilla base oficial de MENTEC, alineada al gobierno `mentecdev-tech/mentec-governance` v0.3.
- Fuente de tareas: este documento ordena el trabajo. Una vez aprobado, cada fila se carga como tarea en Linear (`standards/02`: las tareas viven en Linear). Este archivo no reemplaza a Linear ni a las specs.
- Reglas que aplican a todo el roadmap:
  - Git y `gh` los ejecuta una persona; el agente prepara los comandos y revisa la salida (`standards/01`, `standards/05`).
  - Una tarea = una rama = un PR, con un reviewer humano (U2, U3).
  - Ninguna spec se implementa sin `apruebo` + firma `.sig`; los archivos de gobierno además necesitan `autorizo gobierno` + `.gov.sig` (`docs/SETUP.md` §3).
  - Estados de evidencia: CONFIRMADO, REPORTADO, PROPUESTO, PENDIENTE, NO VERIFICADO, NO APLICA (`GOVERNANCE.md` §9). Ninguna prueba se cierra por razonamiento ni por un CI que no la ejecutó.

## 0. Decisiones del Tech Lead (bloquean etapas posteriores)

| ID | Decisión | Opciones | Bloquea |
|---|---|---|---|
| D1 | Correo personal en `docs/specs/approvals.jsonl` (36 apariciones) y `docs/evidence/template-v2-phase-b.md`, en repositorio público | **APLICADA 2026-12-10T07:15Z:** el usuario ejecutó `gh repo edit … --visibility private`. Verificado con `gh api repos/mentecdev-tech/template-v0`: `visibility=private`, `is_template=true`. El escaneo de secretos y la protección de push estaban `enabled` antes del cambio; ahora la API ya no los devuelve (CONFIRMADO). Que se perdieran por el plan gratuito es NO VERIFICADO; se comprueba en Settings → Code security. S3b se sustituye por gitleaks local (S13) y B4 verificado en auditoría. Pasar a privado no borra la exposición previa: sigue la rotación de Neon DEV (H-10) | E3-03 (sigue: los derivados nacen sin artefactos del origen) |
| D11 | Plataforma de las specs | **DECIDIDA 2026-12-10:** Neon queda como base de demo; las specs se escriben sobre PostgreSQL genérico; derivados N3/N4 en Docker + Dokploy sobre Proxmox, R3/R4 con PostgreSQL propio en Proxmox; Vercel solo N1–N2 | — |
| D12 | `users-management-design` | **DECIDIDA 2026-12-10:** corregir y mantener | — |
| D13 | Reviewer humano de los PR (U3, B3) | **ACTUALIZADA 2026-12-10:** revisa `oztacen`, otra persona con su propia cuenta (confirmado por el usuario; colaborador con permiso `write`). Aprobó y se mergearon los PR #4 a #13. `ronalehm` es la otra cuenta del usuario y no cuenta como reviewer. EXC-005 (#13 de `mentec-governance`) cerrada el 2026-12-10 15:44Z por una persona. Límite: con el repo privado en plan gratuito, los rulesets devuelven 403 ("Upgrade to GitHub Pro or make this repository public"), así que la aprobación obligatoria no se puede forzar técnicamente | Merge de todos los PR |
| D2 | Política de alta de usuarios | **DECIDIDA 2026-12-10:** solo invitación, con Clerk en modo Restricted (propietario: "si. para demo"). `users-access-request` no se porta al template | — |
| D3 | Visibilidad del repositorio | Público · privado. NO VERIFICADO: protección de ramas y escaneo de secretos podrían ser de pago en privados (`GOVERNANCE.md` §10) | E2-02 |
| D4 | CSP efectiva, rate limiting, RLS y mínimo privilegio | Implementar · aceptar el riesgo solo como excepción §8 (issue `excepcion`, Tech Lead, vencimiento; regla vigente desde G1) | E2-04, E2-06, E2-07 |
| D5 | Equipo real para `CODEOWNERS` y número de aprobadores | Handles y estructura | E2-02 |
| D6 | Canal y plazos de reporte para `SECURITY.md` | Correo, formulario o GitHub Security Advisories | E2-02 |
| D7 | Clasificación N/R del template (`GOVERNANCE.md` §3) | **RESUELTA por G1:** plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 | E0-06 |
| D8 | Agente y git/`gh` | **RESUELTA por G1:** el agente ejecuta solo lectura (`standards/01`, «Ejecución de Git»); lo que modifica, una persona | — |
| D9 | Uso de Vercel en el template o solo en derivados | Template · solo derivados | E2-01 (ítem Vercel) |
| D10 | Dónde correr la prueba de 100.000 commits | Máquina local · runner · historial sintético | E2-01 (Fase 2) |

## Etapa 0. Alineamiento al gobierno MENTEC (inmediato)

| ID | Tarea | Regla | Quién ejecuta | Estado |
|---|---|---|---|---|
| E0-01 | Separar el trabajo local en 9 ramas desde `main`: roadmap, 7 specs `template-v0-*` y `users-management-design` (diseño Figma heredado, fuera de la secuencia numerada). Una rama y un PR `[E0-01]` por archivo | U2, U3, `standards/01` | Usuario (Tech Lead) | HECHO 2026-12-10 (ejecutó el usuario; el agente verificó en lectura): Gitleaks 8.30.1 CONFIRMADO con SHA-256 (positivo exit=1 y commit de 64 caracteres; negativo exit=0); 9 archivos escaneados sin hallazgos; respaldo `~/mentec-backups/template-v0-e0-01-20261210-024644` verificado 9/9 al crearlo y al cierre; 9 ramas `docs/e0-01-*` con 1 archivo y 1 commit cada una, idénticas al respaldo (sha256, 9/9); PR #4 (roadmap), #5–#11 (E2-01 a E2-07) y #12 (E2-08) con `checks` y `audit` SUCCESS. Desvío: en la rama del roadmap el push se hizo después de un `STOP` causado por un error del agente en el runbook (formato `hash *ruta` de `sha256sum`); contenido idéntico y Gitleaks posterior sin hallazgos; registrado en INC-001 (#14). Un commit o PR no aprueba ninguna spec |
| E0-02 | Verificar `0 0` al iniciar y cerrar cada sesión | U7 | Usuario (Tech Lead) | HECHO 2026-12-10 (ejecutó el usuario): inicio y cierre con `main` en `0 0` y árbol limpio. Hallazgo: los tokens de `gh` de `mentecdev-tech` y `ronalehm` son OAuth con `repo`, `workflow`, `gist` y `read:org` (S4; P1 de tokens amplios, abierto) |
| E0-03 | Verificar cada spec contra los controles S1–S14 (`standards/03`) y los bloqueantes B1–B8 antes de aprobarla | Nota Engram #101 | Agente propone, Tech Lead aprueba | HECHO 2026-12-10: ninguna spec está lista; detalle en la sección "Resultado de E0-03" |
| E0-04 | Crear `.engram/config.json` con `project_name` y registrar `project_id` en `AGENTS.md` e `Inicio.md` (Obsidian) | U8, `standards/02`, `standards/07` | Agente prepara; `AGENTS.md` es gobierno y requiere `autorizo gobierno` | HECHO 2026-12-10: spec `template-v0-agents-engram-identity` aprobada y firmada (`.sig`) y con autorización de gobierno firmada para `AGENTS.md` (`.gov.sig`). PR #16 (spec) y PR #17 (implementación, merge 18:10:28Z) aprobados por `oztacen`. `.engram/config.json` = `template-v0`; reglas del gobierno al inicio de `AGENTS.md` con el bloque de Next.js idéntico. T3: `Inicio.md` y `.engram/config.json` en `02 - Proyectos/mentec/Internos/template-v0/` del vault. AC-01 a AC-10 CONFIRMADOS; `mem_current_project` devuelve `template-v0` desde el repositorio y desde el vault (origen `config`) |
| E0-05 | Actualizar `README.md`: hoy se titula "Template V2 PRO"; debe decir template-v0, su propósito y su estado técnico | U5 | Agente con spec o modo build | HECHO 2026-12-10: PR #13 aprobado por `oztacen` y mergeado (14:36Z) con CI en verde. Hallazgo aparte: `package.json` sigue con `"name": "next-js-template"` |
| E0-06 | Clasificar el template (N/R) y abrir el dictamen inicial como issue `auditoria` en `mentec-governance`, con IAE y bloqueantes | `GOVERNANCE.md` §3 y §9 | Tech Lead | HECHO 2026-12-10: issue #11 [AUD-001] en `mentec-governance`. Resultado: L2 (IAE 50 %), bloqueante B4 por la importación directa a main (c2eae70). Brechas de esta sesión: P1 camino R3 (S6, S8) · P1 gitleaks S13 · P2 U5/U6/U8 · P2 S12 y CI en main. B4 cubierto por EXC-004 (issue #12, creada 07:10Z). Del Tech Lead: B4, D1 sin aplicar (correo e IDs de Neon DEV públicos), U3/S3b, tokens amplios (S4), alertas de Dependabot (S14) |
| E0-07 | Proponer al Tech Lead corregir `standards/01` "Estado de verificación": Dependabot crea PRs de versión, pero las actualizaciones de seguridad están desactivadas | `GOVERNANCE.md` §7 | Tech Lead | HECHO: incorporado en G1 (PR #9 de `mentec-governance`) |
| E0-08 | Registrar los desvíos de la sesión del 2026-12-10: el agente ejecutó git y `gh`, usó una rama `ci/`, un commit sin alcance y un PR sin formato `[ID]` | `standards/01` | Tech Lead decide si es incidente | HECHO 2026-12-10: INC-001 (#14 en `mentec-governance`, P2, ligado al P1 de tokens amplios) con medidas correctivas y preventivas; comentario con el desvío del push después del `STOP` en E0-01 |

### Resultado de E0-03 (2026-12-10)

Fuentes: dos revisores independientes de solo lectura en esta sesión y la auditoría de la sesión de `mentec-governance` (Engram `mentec-governance` #113). La clasificación N/R está pendiente, así que se evaluó contra la columna N3/N4.

| Spec | Veredicto | Cambios propios |
|---|---|---|
| `template-v0-sha256-ready` | BLOQUEADA | El agente ejecuta git, `gh` y `codex` (choca con `standards/01`:92): pasar la ejecución a una persona. Faltan los ítems de Dokploy y gitleaks. Vercel solo para derivados N1–N2. El respaldo se hace con `git clone --mirror` |
| `template-v0-repo-governance` | REQUIERE CAMBIOS | Falta S13 (gitleaks); la matriz usa IDs `V0-*`, hay que agregar la columna S#. Al menos 1 aprobación humana y sin bypass para merge. Quitar "o autorización expresa por acción". Advertir lo que se pierde con un repo privado. V0-WH contradice la prueba de replay de ±400 s que ya existe |
| `template-v0-authz-api-webhooks` | REQUIERE CAMBIOS | Denegar por defecto `/api/*` (Q1/Q2) pasa a ser obligatorio para derivados N3/N4 (S12). RN de Clerk Restricted (D2) con verificación hecha por una persona. Excluir `users-access-request`. Webhooks de pago deduplicados por id de evento (PG4). El PASS "350 pruebas" no tiene salida adjunta |
| `template-v0-rate-limiting` | REQUIERE CAMBIOS | Las opciones suponen Vercel y Neon: para N3/N4 son Dokploy y PostgreSQL en Proxmox (`standards/04`, `standards/06`). El override de infraestructura se convierte en ADR + Tech Lead. AC-10 no se puede verificar |
| `template-v0-audit-logs-secrets-deps` | REQUIERE CAMBIOS (bloqueante B7) | RN-06 y AC-15 dejan pasar una vulnerabilidad crítica de desarrollo. Adoptar gitleaks en pre-commit (S13) en vez de dejar la herramienta abierta. El registro de residuales de 9 campos duplica las excepciones §8. AC-18, AC-19 y T12 pasan a una persona. Registrar incidente S11 si un escaneo toca una credencial real |
| `template-v0-csp-hsts` | REQUIERE CAMBIOS | La evidencia en preview de Vercel solo vale para N1–N2; en N3/N4 se repite en UAT sobre Dokploy. El recorrido D4 se hace con aceptar invitación, más un negativo de registro público |
| `template-v0-neon-privileges-rls` | REQUIERE CAMBIOS; Fase 2 bloqueada hasta fijar R | Separar el modelo de roles PostgreSQL de Neon (R3/R4 van en Proxmox). Respaldo verificado antes de `0006` (S8, B5). En N3+ el operador es el Tech Lead (S7). Contraseñas en Bitwarden y Dokploy. El inventario de tablas suma los contadores de rate limiting y la tabla de auditoría |
| `users-management-design` | REQUIERE CAMBIOS | Destino `ronalehm/next-js-template-v2` (U1): pasa a `mentecdev-tech/template-v0`, con referencias a rutas locales. La matriz deja al admin cambiar roles, contra D37 (`auth-clerk-neon.md`:228, "Cambiar rol es solo de superadmin"). P3 ya está resuelta por la migración `0002`. Normalizar la cabecera |

**Estado tras la corrección del 2026-12-10:** se aplicaron las correcciones transversales y los cambios propios que no dependen del PR de `mentec-governance`. Verificado en disco: las 8 siguen en borrador, no queda "propietario" ni "autorización expresa", y cada una tiene su sección de rama y PR y el reviewer humano, hoy resuelto (D13). AC finales:

| Spec | AC |
|---|---|
| `sha256-ready` | 25 |
| `repo-governance` | 18 |
| `authz-api-webhooks` | 19 |
| `rate-limiting` | 13 |
| `audit-logs-secrets-deps` | 25 |
| `csp-hsts` | 19 |
| `neon-privileges-rls` | 21 |
| `users-management-design` | 8 CA |

Pendiente para aprobarlas: revisar los IDs de rama y PR (`E2-0x`) cuando las tareas estén en Linear. D13 (reviewer `oztacen`) y el merge de G1 ya están resueltos.

**Correcciones transversales (una sola vez en todas las specs):**
1. "Propietario" no es un rol del gobierno: se usa Tech Lead o Project Owner (`GOVERNANCE.md` §2).
2. La DoD cierra con el veredicto de un agente reviewer: falta el reviewer humano en el PR (U3, B3). `docs/SETUP.md`:422/434 tiene el mismo problema.
3. Las ramas, el título `[ID]` y las 3 secciones del PR no están declarados; la fase cuenta como una tarea.
4. Un PASS sin comando, fecha y salida no es evidencia.
5. Ninguna spec asume Neon y Vercel para todo derivado; README.md:9-11 tiene el mismo problema.

**Reglas G1 de `mentec-governance`: VIGENTES.** PR #9 mergeado el 2026-12-10 06:58 UTC (commit `5d8987c`), verificado con `gh pr view 9` y leyendo `GOVERNANCE.md` en main. El merge sin reviewer está cubierto por EXC-003 (issue #10). Ya se aplicaron en las 8 specs, donde no queda ninguna marca "pendiente del PR". Con esto quedan resueltos D4, D7, D8 y E0-07:

1. **Clasificación de las plantillas (D7, E0-06):** una plantilla es N2, pero cumple los controles de la columna N3 y de R3 porque sus derivados los heredan.
2. **Estados de evidencia:** PASS con comando, fecha y salida equivale a CONFIRMADO. FAIL es un hallazgo CONFIRMADO. NO EJECUTADO equivale a NO VERIFICADO.
3. **Riesgo aceptado (D4):** todo riesgo aceptado, sea o no un control del gobierno, va por un issue `excepcion` del §8, sin crear un registro nuevo.
4. **Git por agentes (D8):** los agentes pueden ejecutar git de solo lectura (status, log, diff). Lo que modifica el repositorio lo ejecuta una persona.
5. **Dependabot:** corrección en `standards/01` (E0-07).

Siguen como PROPUESTO en `GOVERNANCE.md` §10, y mientras tanto los definen las specs: logs con datos personales, cabeceras de seguridad y rate limiting.

`users-recover-prior-invitation` no existe en el workspace ni en Engram (búsqueda de ambas sesiones). E3-02 sigue siendo reproducir la falla en un entorno aislado y redactar la spec.

**Hallazgos del repo sumados a la Etapa 0:**
- `README.md`:185 afirma que `main` tiene el ruleset `main-protection`. Eso era del repo de origen: en template-v0 no hay ruleset (verificado con `gh api` el 2026-12-10). Se corrige en E0-05.
- `AGENTS.md` solo tiene el bloque de Next.js, así que Codex y OpenCode no ven las reglas de `CLAUDE.md` (U6). Va en E0-04.
- `docs/SETUP.md`:260 dice "orden expresa" sin decir de quién: debe ser el Tech Lead (`standards/04`). Archivo de gobierno.

## Etapa 1. Pull requests abiertos

| ID | Tarea | Estado |
|---|---|---|
| E1-01 | PR #3: evidencia de CI con SHA-256 conservada en el comentario de cierre (run 48479787149) | CONFIRMADO |
| E1-02 | PR #2 (TypeScript 7.0.2): mantener bloqueado. Causa: "typescript-eslint does not support TS 7.0" (peer `<6.1.0` vía `eslint-config-next`). Ignorar la versión mayor en `dependabot.yml` (spec `template-v0-repo-governance`, T5) | CONFIRMADO causa · PENDIENTE ignore |
| E1-03 | PR #1 (Dependabot, 12 actualizaciones). Inventario completo: `@clerk/nextjs` 7.10.0→7.12.2, `@neondatabase/serverless` 1.2.1→1.2.2, `@tanstack/react-query` 5.107.1→5.108.6, `axios` 1.21.1→1.22.0, `lucide-react` 1.73.0→1.88.0, `next` 16.4.6→16.5.0, `@types/node` 26.6.6→26.6.11, `@types/react` 19.3.0→19.3.3, `eslint` 10.15.0→10.16.0, `eslint-config-next` 16.4.6→16.5.0, `shadcn` 4.23.0→4.24.1, `vitest` 5.1.0→5.1.2. Seguridad: `gh api advisories` (2026-12-10) sin advisories para las versiones actuales de los 10 paquetes consultados; es mantenimiento, no corrección de seguridad. CI `checks` y `audit` SUCCESS | Inventario y notas HECHOS; PENDIENTE regresión local y decisión de merge |
| E1-04 | PR #4 a #13 de la Etapa 0 (roadmap, 8 specs en borrador y README): CI en verde; revisión y merge humanos bajo EXC-005. El merge no aprueba ninguna spec | HECHO 2026-12-10: los 10 PR aprobados por `oztacen`, revisión independiente de agente sin bloqueos, CI en verde y mergeados con `--merge` entre 14:35Z y 14:41Z; `main` en `0d76f37`, `0 0`. Las 8 specs siguen en borrador |

## Etapa 2. Specs en borrador, en orden de ejecución

Orden aprobado (Engram #101): una spec = una rama = un PR; la siguiente rama nace de `main` después del merge de la anterior; solo la fase actual.

| Orden | ID | Spec | Fases | Depende de | Decisiones |
|---|---|---|---|---|---|
| 1 | E2-01 | `template-v0-sha256-ready` (25 AC) | F1 pruebas locales: HECHO 2026-12-13 (PR #20, aprobado por `oztacen`, CI en verde; 15 AC de F1 cumplidos; todo PASS salvo I-03b FAIL, ver H-21; informe `docs/security/sha256-readiness.md`) · F2 rendimiento 1.000/10.000/100.000 commits, integraciones externas y Git 3.0 cuando haya versión: PENDIENTE de aprobación aparte | — | D9, D10 |
| 2 | E2-02 | `template-v0-repo-governance` (18 AC) | F1 matriz de seguridad, `SECURITY.md`, `CODEOWNERS`, `dependabot.yml`, fijación de Actions, propuesta de ruleset, PRs #1/#2 | E0-01 | D3, D5, D6. Dependencia: rulesets no disponibles con repo privado en plan gratuito (403) |
| 3 | E2-03 | `template-v0-authz-api-webhooks` (19 AC) | F1 inventario de rutas y acciones con tests negativos · F2 endurecimiento | E2-02 | D2 (Clerk Restricted, Q5) |
| 4 | E2-04 | `template-v0-rate-limiting` (13 AC) | F1 decisión · F2 implementación | E2-03 (inventario) | D4 |
| 5 | E2-05 | `template-v0-audit-logs-secrets-deps` (25 AC) | F1 logs · F2 dependencias · F3 secretos | E2-02 (`dependabot.yml`) | — |
| 6 | E2-06 | `template-v0-csp-hsts` (19 AC) | F1 medición y HSTS sobre HTTPS real · F2 CSP efectiva con política propia | E2-02, E2-04 | D4 |
| 7 | E2-07 | `template-v0-neon-privileges-rls` (21 AC) | F1 decisión · F2 mínimo privilegio | — | D4 |
| 8 | E2-08 | `users-management-design` (diseño Figma) | Independiente; no toca `lib/roles.ts` hasta cerrar E2-07 | — | — |

## Etapa 3. Specs por redactar

| ID | Tema | Contenido | Depende de |
|---|---|---|---|
| E3-01 | Escalabilidad y derivación limpia | Guarda de destino, lock y checksum en `scripts/db-migrate.mjs`; checklist o script para derivar (nombre del paquete, enlaces al origen); quitar dependencias sin uso (`axios`, `zustand`, `@tanstack/react-query`, `@tanstack/react-table`: 0 imports); helper de logs común | — |
| E3-02 | Falla de diseño confirmada por el propietario: un usuario borrado directamente en Clerk queda trabado con la política solo invitación | La fila sigue `active` con `clerk_deleted_user_id`, el correo no se puede reinvitar y solo "Recuperar acceso" (SYNC-1) lo destraba. Localizar `users-recover-prior-invitation` (citada en `template-v2-pro/docs/specs/users-access-request.md` RN-07, no presente en el workspace) o reproducir la falla en un entorno aislado; luego spec. Clerk en Restricted pasa a ser paso obligatorio del checklist de derivados | — |
| E3-03 | Gobierno heredado en derivados | Qué hace un derivado con `approvals.jsonl`, `.sig`/`.gov.sig`, `docs/evidence/` y `docs/patches/` del origen; datos personales | D1 |
| E3-04 | Solicitud de acceso | NO APLICA por D2: `users-access-request` queda en `template-v2-pro` sin portar | — |

## Etapa 3b. Pendientes heredados de template-v2-pro

Fuentes: inventario de `template-v2-pro/docs/specs` (2026-12-10) y memoria Engram `next-js-template-v2` #79. Las 23 specs aprobadas de v2-pro ya están en v0; la única que no está es `users-access-request` (borrador, NO APLICA por D2). Regla del propietario registrada en Engram #97: lo que no se terminó hasta el 2026-12-09 se descarta, salvo que sea crítico. Cada fila se cierra como **llevar a v0**, **descartar** o **operativo de una instancia** (no es del template).

### A. Afectan al código o al gobierno de template-v0

| ID | Pendiente | Estado | Propuesta |
|---|---|---|---|
| H-01 | Casillas sin marcar en specs aprobadas heredadas (AC y plan): `auth-clerk-neon` 64, `template-v2-uat-workflow` 36, `sync-2-detection` 32, `account-profile-custom-fields` 26, `users-hard-delete` 24, `template-v2-professional-workflow` 22, `governance-product-uat-commands` 19, `governance-product-uat-agent` 18, `users-admin-edit` 18, `account-profile-contact` 17, `users-admin-edit-role` 17, `template-v2-dependency-security` 17, `governance-sdd-reliability` 14, `ci-pr-checks` 13, `template-v2-odd-sdd-optimization` 12, `template-v2-dependency-security-transitive` 11, `auth-home-redirect` 6, `docs-async-rsc-tests` 5, `security-sec-1` 1, `sync-3-webhooks` 1 | NO VERIFICADO: una casilla sin marcar puede ser trabajo hecho sin marcar o trabajo pendiente | Conciliar spec por spec con evidencia; lo terminado sin marca se marca con evidencia del reviewer, lo no hecho se descarta o pasa a una spec v0 |
| H-02 | Firmas de SEC-1 y SYNC-3 que fallaron la verificación pese a coincidir el hash | NO VERIFICADO en v0 | Correr el verificador del hook sobre las firmas heredadas; re-firmar lo que falle |
| H-03 | Rutas personales reales en los fixtures de `.claude/hooks/spec-approval.test.mjs` | PENDIENTE | Anonimizar (archivo de gobierno: requiere `autorizo gobierno`); se suma a E3-03 |
| H-04 | PRODUCT-E1 (agente `product`): commit selectivo pendiente en v2-pro | NO VERIFICADO si el contenido de v0 es el final | Comparar los archivos del agente `product` de v0 con la última versión aprobada |
| H-05 | BOOTSTRAP-1 (Fase A: `components/ui/alert.tsx`) en borrador | Sin spec en el workspace | Descartar (regla #97) salvo que se necesite para E3-01 |
| H-06 | Seguimiento UAT-1-ADJ-01 de `users-logs-hardening` | PENDIENTE | Se integra en `template-v0-audit-logs-secrets-deps` (Q1) |
| H-07 | Activar CSP efectiva y verificar HSTS sobre HTTPS | PENDIENTE | Ya cubierto por E2-06 |
| H-08 | PRs de Dependabot uno a uno | PENDIENTE | Ya cubierto por E1-02 y E1-03 |
| H-09 | Spec `users-recover-prior-invitation` | No está en el workspace | Ya cubierto por E3-02 |
| H-21 | Validador `REV` de `.claude/hooks/spec-approval.mjs:541`: la alternativa hexadecimal es `[0-9a-fA-F]{7,40}` (largo de SHA-1); los ids de 64 se admiten solo por la alternativa genérica de nombres de referencia y ningún test lo fija (E2-01 F1, I-03b) | FAIL CONFIRMADO; severidad propuesta baja, no bloquea release (la confirma el Tech Lead) | Spec aparte con `autorizo gobierno`: ampliar a `{7,64}` y agregar tests con ids de 64 y abreviaturas; o excepción §8 si no se corrige antes de la release |
| H-22 | Scripts `scripts/git-sha256/*.sh`: no comprueban la redacción del secreto en `gitleaks dir` (R3-004) y terminan con exit 0 aunque haya `DEVIATION` (R3-005). Sugerencias de la revisión Gentle AI del PR #20, no bloqueantes | PENDIENTE | Aplicar en la Fase 2 de E2-01 o en una spec propia; cambiar los scripts exige volver a ejecutarlos y actualizar la evidencia |

### B. Operativos de instancias de v2-pro (DEV, DEV Beta, PROD, EUA), no del template

| ID | Pendiente | Prioridad | Propuesta |
|---|---|---|---|
| H-10 | Rotar la credencial de Neon DEV expuesta | P0 | Mantener el compromiso al 2026-12-31 (riesgos transversales) |
| H-11 | Confirmar la migración 0004 en DEV y PROD; AC-01..AC-26 de UX-1; UX1-ADJ-01; decisión P-UX1-7 | Media | Cerrar en v2-pro o en AppMADRE, según qué instancia siga viva |
| H-12 | Despliegue de SYNC-3: migración 0005, endpoint del webhook en Clerk y secreto de firma | Media | Ídem; en el template queda documentado en README e INSTALACION |
| H-13 | UAT DEV de USERS-DELETE y evidencias de USERS-1/1b | Media | Ídem |
| H-14 | Brief corregido para las rondas UAT: el host de Neon UAT coincidía con DEV Beta (datos reales) | Alta | Obligatorio antes de cualquier ronda UAT nueva, en v2-pro o en v0 |
| H-15 | Copias de `.env` en el worktree de baseline de SEC-1 y `CLERK_SECRET_KEY` exportada en una sesión UAT-2 | Alta | Verificar y limpiar en la estación (P1 de secretos dispersos, `GOVERNANCE.md` §10) |

### C. Espacio de trabajo

| ID | Pendiente | Propuesta |
|---|---|---|
| H-16 | Ramas, worktrees y stash de v2-pro (más de 25 ramas listadas en #79) | Auditoría semanal (U7): conservar solo lo crítico, según la regla #97 |
| H-17 | Futuro de `template-v2-pro` una vez que v0 sea la plantilla oficial | Decidir si se archiva como `-sha1-archivo` (`standards/01`), sin borrar |
| H-18 | `~/.claude/settings.json` del usuario tenía `"disableAllHooks": true` (modificado el 2026-12-10 00:51 -05): apagó la guardia de gobierno y la verificación de secretos del proyecto durante la sesión del 2026-12-10. Sin daño verificado: los cambios de la sesión fueron specs en borrador, roadmap y README | CORREGIDO por el usuario el 2026-12-10; registrar en INC-001 (`mentec-governance#14`) y verificar con `/hooks` al iniciar cada sesión |
| H-19 | El hook `spec-approval` solo autoriza gobierno si el plan de la spec tiene casillas `- [ ]`; un plan en tabla se lee como «plan terminado» | CORREGIDO en la spec de E0-04; las specs nuevas escriben el plan con casillas |
| H-20 | Carpeta `.atl/` (registro de skills generado por Gentle AI) sin seguimiento, con rutas absolutas de la estación | Excluida en `.gitignore` (PR de cierre de E0-04) |

## Etapa 4. Criterios de release de Template V0

1. Sin bloqueantes B1–B8 abiertos; IAE registrado en el dictamen (E0-06).
2. U1–U9 cumplidos o con NO APLICA justificado (incluye E0-04 y E0-05).
3. `main` protegida según la decisión D3 (ruleset, checks y audit requeridos).
4. HSTS verificado con `curl -I` sobre HTTPS real; CSP efectiva o riesgo aceptado por escrito (D4).
5. Decisión escrita sobre rate limiting, RLS y mínimo privilegio (D4).
6. Política de alta documentada en el checklist de derivados (D2) y E3-02 resuelta.
7. `template-v0-sha256-ready` Fase 1 con evidencia PASS por ítem; lo externo figura como NO VERIFICADO con su motivo.
8. PR #1 integrado tras regresión; PR #2 bloqueado o resuelto.
9. Sin credenciales, bases provisionadas, usuarios reales ni bypass de autenticación en el template.

## Riesgos transversales (fuera del repositorio)

| Riesgo | Prioridad | Estado |
|---|---|---|
| Credencial de Neon DEV de `template-v2-pro` expuesta en registros de sesión | P0 | Rotación comprometida al 2026-12-31 (`GOVERNANCE.md` §10) |
| Engram y vault sin respaldo fuera de la estación | P0 | PENDIENTE |
| Tokens de `gh` con scopes amplios usados por agentes | P1 | PENDIENTE: confirmado 2026-12-10, tokens OAuth de `mentecdev-tech` y `ronalehm` con `repo`, `workflow`, `gist` y `read:org`. Relacionado con INC-001 (#14) |
| Otra sesión trabajando sobre las mismas specs (Engram #101) | — | Coordinar antes de editar specs |
