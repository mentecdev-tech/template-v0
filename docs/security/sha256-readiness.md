# Template V0: preparación para SHA-256 / Git 3.0 (informe)

- Spec: `docs/specs/template-v0-sha256-ready.md` (`SPEC-template-v0-sha256-ready`).
- Alcance de este informe: **Fase 1 ejecutada; Fase 2 pendiente**. La Fase 1 cubre las pruebas locales y deterministas. La Fase 2 (rendimiento, servicios externos, Dokploy, Git 3.0) se aprueba aparte y completa este informe.
- Fecha: 2026-12-13.
- Ejecutó las pruebas: `ronalehm` (persona), en Git Bash (RN-12). Los scripts los escribió el agente; ningún agente ejecutó `git`, `gh`, gitleaks ni los scripts.
- Gobierno: MENTEC v0.3 (`mentec-governance`).

## Reglas textuales del usuario

1. «No confundir la integridad SHA-256 de las specs con los identificadores de objetos Git ni las firmas digitales.»
2. «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»

Por la regla 2, cada fila en PASS tiene en su documento de evidencia el comando exacto, la fecha, la salida real y quién ejecutó. Una fila sin eso queda NO EJECUTADO.

## Tres cosas distintas

| Concepto | Qué es | Dónde aparece en este repo | Comando que lo prueba |
|---|---|---|---|
| Integridad SHA-256 de una spec | Hash SHA-256 que calcula `.claude/hooks/spec-approval.mjs` sobre el contenido de una spec (sin el valor de `Estado` ni las casillas marcadas). Declara qué texto se aprobó | Campo `hash` (64 hex) de cada línea de `docs/specs/approvals.jsonl`; línea 4 de la declaración que se firma | `node.exe .claude/hooks/spec-approval.mjs statement <spec>` (I-04a); lectura del ledger (I-05) |
| Identificador de objeto Git | Nombre de un objeto Git (commit, árbol, blob, tag). Mide 64 caracteres en SHA-256 y 40 en SHA-1, según `extensions.objectFormat` | Todos los commits del repo (formato `sha256`) | `git rev-parse --show-object-format`; `git rev-parse HEAD` (HF-01, I-01, I-03c) |
| Firma digital SSH | Firma con una clave SSH (`ssh-keygen -Y`, `gpg.format=ssh`) sobre un contenido: una declaración de aprobación, un commit o un tag | `docs/specs/<slug>.md.sig` y `.gov.sig`; commits y tags firmados | `ssh-keygen -Y verify` (I-04a); `git verify-commit` (I-04b); `git verify-tag` (I-04c) |

Un PASS de una no certifica las otras. Ejemplo: I-04a prueba que la firma SSH cubre la declaración (que contiene el hash de la spec), pero no dice nada del formato de los ids de objeto Git; eso lo prueban I-01 e I-03c.

Aclaración: el campo `sig` de cada línea del ledger tampoco es una firma SSH. Es un HMAC-SHA-256 que el hook calcula con su clave local (`.claude/hooks/spec-approval.mjs:130`) para detectar líneas falsificadas. La firma SSH del usuario está en el archivo `.sig` de cada spec.

## Equivalencia con estados de evidencia (`GOVERNANCE.md` §9)

| Estado del ítem | Estado de evidencia |
|---|---|
| PASS con comando, fecha y salida | CONFIRMADO |
| PASS sin alguno de esos datos | REPORTADO |
| FAIL | Hallazgo CONFIRMADO |
| NO EJECUTADO | NO VERIFICADO |

## Estado por ítem

Estados permitidos: NO EJECUTADO, PASS con salida, FAIL (RN-03). La columna «Comando» remite a la sección del documento de evidencia en `docs/evidence/` que contiene el comando exacto, la fecha y la salida.

### Hechos ya probados

| ID | Ítem | Comando | Evidencia esperada | Estado | Motivo o condición |
|---|---|---|---|---|---|
| HF-01 | Object format `sha256` | `template-v0-sha256-refs-hooks.md` § HF-01 | `sha256` | PASS con salida | — |
| HF-02 | CI completo en verde sobre SHA-256 | Fase 2 (`template-v0-sha256-external.md`) | `success` y cada job `success` | NO EJECUTADO | Reconfirmación de Fase 2, con token *fine-grained* de solo lectura (RN-14). Conserva su evidencia previa (run 48479787149) |
| HF-03 | Push con commits de 64 caracteres | Fase 2 (`template-v0-sha256-external.md`) | `64` | NO EJECUTADO | Reconfirmación de Fase 2. Conserva su evidencia previa |
| HF-04 | Sin 40 hex ni sha1 en el código | `template-v0-sha256-refs-hooks.md` § HF-04 | Sin resultados, o hallazgos listados y juzgados | PASS con salida | 26 líneas, todas en documentación histórica (ids del repo SHA-1 anterior) o el nombre `-sha1-archivo` de H-17; ninguna en código |
| HF-05 | gitleaks 8.30.1 lee SHA-256 | `template-v0-sha256-vcs-ops.md` § HF-05 | `8.30.1` | PASS con salida | — |

### Fase 1

| ID | Ítem | Comando | Evidencia esperada | Estado | Motivo o condición | Severidad y bloquea release |
|---|---|---|---|---|---|---|
| I-01 | Referencias de 40 y 64 caracteres | `template-v0-sha256-refs-hooks.md` § I-01 | 64 en sha256; 40 en sha1; la referencia de 40 caracteres es rechazada en el repo sha256 | PASS con salida | — | — |
| I-02 | Hooks y agentes SDD/ODD | `template-v0-sha256-refs-hooks.md` § I-02 | Sin resultados, o cada hallazgo con ruta:línea y veredicto | PASS con salida | Un resultado (`rev-parse --short` en la allowlist de un test), juzgado sin suposición de longitud. La búsqueda no detecta cuantificadores de regex como `{7,40}`: ver I-03b | — |
| I-03a | Validador REV: capa sintáctica | `template-v0-sha256-refs-hooks.md` § I-03a | Tests del hook en verde; V64, A7 y A12 admitidos; X1 a X3 negados; I40 y N64 registrados | PASS con salida | V64, A7 y A12 admitidos; X1 a X3 negados; I40 y N64 admitidos (registrado); 85 tests del hook en verde | — |
| I-03b | Validador REV: suposición de formato | `template-v0-sha256-refs-hooks.md` § I-03b | Patrón literal citado; una suposición de longitud de 40 es FAIL con severidad propuesta | **FAIL** | La alternativa hexadecimal es `[0-9a-fA-F]{7,40}` (largo de SHA-1); un id de 64 solo entra por la alternativa genérica, y ningún test fija ese caso | Propuesta: baja; no bloquea la release (sin efecto funcional hoy). La confirma el Tech Lead |
| I-03c | Resolución efectiva por Git | `template-v0-sha256-refs-hooks.md` § I-03c | V64, A7 y A12 resuelven al mismo id de 64; I40 y N64 no resuelven; en sha1 el id de 40 resuelve | PASS con salida | — | — |
| I-04a | Firmas SSH de aprobaciones | `template-v0-sha256-signatures-ledger.md` § I-04a | `Good "spec-approval" signature`; falla con la declaración alterada | PASS con salida | — | — |
| I-04b | Firmas SSH de commits | `template-v0-sha256-signatures-ledger.md` § I-04b | `Good "git" signature`; falla con la clave ausente | PASS con salida | — | — |
| I-04c | Firmas SSH de tags | `template-v0-sha256-signatures-ledger.md` § I-04c | `Good "git" signature`; el tag sin firmar falla | PASS con salida | — | — |
| I-05 | Ledger de aprobaciones | `template-v0-sha256-signatures-ledger.md` § I-05 | JSON válido; ningún campo depende de 40 caracteres; tests en verde en la copia; repo real sin cambios | PASS con salida | 40 líneas JSON válidas, `hash` y `sig` de 64; ledger y firmantes sin cambios | — |
| I-11 | clone, pull, push, merge, worktrees y tags | `template-v0-sha256-vcs-ops.md` § I-11 | Exit 0 en cada operación; clone en `sha256`; `ls-remote` con ids de 64; push a SHA-1 rechazado | PASS con salida | — | — |
| I-12 | Respaldo, restauración e integridad | `template-v0-sha256-vcs-ops.md` § I-12 | `fsck` sin errores en espejo y restauración; `HEAD` y referencias idénticos; `sha256`; objeto corrompido detectado | PASS con salida | — | — |
| I-16 | gitleaks con SHA-256 | `template-v0-sha256-vcs-ops.md` § I-16 | Limpio: exit 0 en `git` y `dir`; con secreto: exit distinto de 0, commit de 64 y secreto redactado | PASS con salida | — | — |

### Fase 2 (pendiente)

| ID | Ítem | Evidencia esperada | Estado | Motivo o condición | Procedimiento para derivados |
|---|---|---|---|---|---|
| I-06a | GitHub Actions | Jobs `checks` y `audit` en `success` con los pasos ejecutados | NO EJECUTADO | Fase 2, sin aprobar; requiere token de solo lectura (RN-14) | — |
| I-06b | Dependabot | PR de Dependabot con `headRefOid` de 64; YAML válido | NO EJECUTADO | Fase 2, sin aprobar | — |
| I-07 | GitHub CLI y API | `64` en ambos largos | NO EJECUTADO | Fase 2, sin aprobar; requiere token de solo lectura (RN-14) | — |
| I-08a | Claude Code | Versión y salida del hook aportada por el usuario | NO EJECUTADO | Fase 2, sin aprobar; ejecución interactiva del usuario | — |
| I-08b | Codex | Versión y referencia de 64 | NO EJECUTADO | Fase 2, sin aprobar | — |
| I-09 | Vercel | Procedimiento para derivados N1–N2 | NO EJECUTADO | Fase 2, sin aprobar | Solo derivados N1–N2 (RN-13); se escribe en la Fase 2 |
| I-10 | GitHub Template y derivados | `is_template`; derivado local en `sha256` | NO EJECUTADO | Fase 2, sin aprobar | Se escribe en la Fase 2 |
| I-13 | Rendimiento 1.000, 10.000 y 100.000 | Tabla con los tres tamaños | NO EJECUTADO | Fase 2, sin aprobar; Q4 abierta (dónde se ejecuta) | — |
| I-14 | Git 3.0 | Sin versión oficial 3.x: NO EJECUTADO con esa condición | NO EJECUTADO | Fase 2, sin aprobar; además, solo cuando exista una versión oficial 3.x disponible para certificación (RN-08) | — |
| I-15 | Dokploy | Commit de 64 igual al de la rama desplegada | NO EJECUTADO | Fase 2, sin aprobar; Q6 abierta (derivado N3/N4 disponible) | Derivados N3/N4 (RN-13); se escribe en la Fase 2 |

## Hallazgos FAIL

| ID | Hallazgo | Severidad propuesta | Bloquea release | Corrección |
|---|---|---|---|---|
| I-03b | `REV` (`.claude/hooks/spec-approval.mjs:541`) limita la alternativa hexadecimal a 40 caracteres. Los ids de 64 se admiten por la alternativa genérica de nombres de referencia, sin test que lo fije | Baja | No (propuesta) | Spec aparte con `autorizo gobierno`: ampliar a `{7,64}` y agregar tests con ids de 64 y abreviaturas. Esta spec no edita el hook (RN-15, AC-21) |

La severidad y el bloqueo son propuestas: los confirma el Tech Lead. Si el FAIL no se corrige antes de la release, solo se acepta como excepción del §8 (`mentec-governance`).

## Alcance y limpieza (Fase 1)

- Las pruebas corrieron en copias desechables (`mktemp -d`); los tres scripts informan `CLEANUP: ... removed`, con las claves de prueba y el secreto sintético incluidos.
- En las tres corridas, `git status --porcelain` del repo real fue idéntico antes y después. El hash de `docs/specs/approvals.jsonl` y de `~/.claude/spec-allowed-signers` no cambió (I-05).
- Límite de RN-11: los tests del hook usan el `node_modules` real a través de un enlace, con las cachés de Vitest desactivadas; `git status` no detectaría escrituras ahí porque está ignorado.
- No se editaron hooks, agentes, gobierno, `ci.yml`, el ledger ni firmas.
- La rama también lleva los cambios de la aprobación de esta spec, que no son archivos de la fase y van en un commit aparte: la línea nueva de `docs/specs/approvals.jsonl` y `Estado: aprobado` (los escribió el hook al registrar `apruebo`) y `docs/specs/template-v0-sha256-ready.md.sig` (firma del usuario).
- Ítems con servicios propios: ninguno en la Fase 1; los procedimientos para derivados se escriben en la Fase 2.

## Veredicto

No se emite veredicto go / no-go en la Fase 1: lo propone el informe final de la Fase 2 y lo aprueba el Tech Lead (RN-15).
