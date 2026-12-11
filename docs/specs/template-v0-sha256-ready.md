# Template V0: SHA-256 / Git 3.0 ready (auditoría y pruebas reproducibles)

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-sha256-ready
- Riesgo: alto (hooks, agentes, firmas, CI/CD e integraciones externas se auditan; ninguno se modifica)
- Ruta: SDD-ADVANCED (disparadores: hooks y agentes, infraestructura/CI/CD, integraciones externas)
- Fase actual: Fase 1
- Gobierno: MENTEC v0.3 (`mentec-governance`: `GOVERNANCE.md`, `standards/01`, `03`, `04`, `06`)
- Clasificación: evaluada contra la columna N3 y R3; plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»)

## Objetivo

Origen, cita verbatim del pedido del usuario:

> "Continuar con la consolidación del Template V0 como estándar tecnológico corporativo de MENTEC. El objetivo no es únicamente cerrar los pendientes del Template V2, sino establecer una base segura, escalable, reutilizable y preparada para Git 3.0 con SHA-256."

> "mantener SHA-256 como formato nativo. Auditar y probar: referencias Git de 40 y 64 caracteres; hooks y agentes SDD/ODD; validador REV de spec-approval.mjs; firmas SSH de aprobaciones, commits y tags; ledger de aprobaciones; GitHub Actions y Dependabot; GitHub CLI y API; Claude Code y Codex; Vercel; GitHub Template y creación de derivados; clone, pull, push, merge, worktrees y tags; backup, restauración e integridad; rendimiento con historiales de 1.000, 10.000 y 100.000 commits."

Ítem adicional pedido: "Compatibilidad con Git 3.0 cuando exista una versión disponible para certificación". No hay fecha oficial de Git 3.0: esta spec no asume ninguna y condiciona esa certificación a que exista una versión disponible.

Ítems añadidos por el gobierno MENTEC (`standards/01`, «Condiciones para migrar un repositorio crítico», punto 3, y «Estado de verificación»: «NO VERIFICADO: Dokploy, Vercel y gitleaks con SHA-256»): Dokploy (I-15) y gitleaks (I-16).

Restricciones del usuario: "no credenciales, no bases provisionadas, no usuarios reales, no bypass de autenticación; mantener scripts y documentación para que cada proyecto derivado configure sus servicios; no modificar archivos de gobierno ni cambios sensibles sin autorizaciones."

Reglas textuales del usuario (se cumplen literalmente, ver RN-01 y RN-02):

1. "No confundir la integridad SHA-256 de las specs con los identificadores de objetos Git ni las firmas digitales."
2. "No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente."

Para quién: el Tech Lead y el equipo de MENTEC que mantienen Template V0 y los derivados, que necesitan saber con evidencia qué funciona sobre SHA-256 y qué debe verificar cada derivado con sus propios servicios.

Esta spec es independiente. La spec `template-v0-repo-governance` (gobierno del repo y matriz de seguridad) se referencia solo por slug: nada de lo que se hace aquí requiere que esté aprobada, ejecutada ni cerrada. Los hallazgos FAIL se entregan en el informe con las columnas de la matriz de seguridad para que el Tech Lead los incorpore donde decida; esta spec no edita la matriz.

Dos fases, cada una entregable por sí misma:

- Fase 1: pruebas locales y deterministas sobre copias desechables (referencias, hooks/agentes/REV, firmas, ledger, operaciones Git, respaldo e integridad, gitleaks) e informe parcial.
- Fase 2: rendimiento con 1.000, 10.000 y 100.000 commits, ítems con servicios externos (Actions, Dependabot, `gh`, Claude Code, Codex, Vercel, Dokploy, GitHub Template), Git 3.0 e informe final.

Autorización: `apruebo docs/specs/template-v0-sha256-ready.md` más firma `.sig` autoriza la fase actual (`docs/SETUP.md`, «Autorizaciones»). Esta spec no lista rutas sensibles ni de gobierno, por lo que no requiere `autorizo gobierno`.

## Alcance y reglas

- Incluye: scripts reproducibles en `scripts/git-sha256/`, evidencia por ítem, informe consolidado, procedimientos para que cada derivado verifique lo que exige credenciales o servicios propios.
- No incluye:
  - Editar hooks, agentes, `.claude/settings.json`, `CLAUDE.md`, `AGENTS.md`, `.mcp.json`, `docs/SETUP.md`, `docs/specs/approvals.jsonl`, firmas `.sig`/`.gov.sig` ni `.github/workflows/`. Un defecto hallado se registra como FAIL y se corrige en spec aparte con su autorización de gobierno.
  - Que un agente ejecute git, `gh`, push, PR o cualquier acción remota (crear repos en GitHub, abrir, modificar, cerrar o fusionar PR, cambiar ajustes remotos): los ejecuta una persona (RN-12) con los comandos de `## Comandos exactos del usuario`.
  - Credenciales, bases provisionadas, usuarios reales, bypass de autenticación, despliegues o datos reales. Ítems que los exijan quedan NO EJECUTADO con procedimiento para derivados.
  - Usar la clave `spec_approval` del usuario, `~/.claude/spec-allowed-signers` real ni el ledger real `docs/specs/approvals.jsonl`; ejecutar el modo `record` del hook.
  - Migrar el repo a otro formato de objetos: SHA-256 se mantiene como nativo.
  - Migrar código del template de Neon a otro PostgreSQL o de Vercel a Dokploy: Neon queda como base de demo del template (RN-13).
  - Gobierno del repo, matriz de seguridad, `SECURITY.md`, `CODEOWNERS`, rulesets: spec `template-v0-repo-governance`.
- RN-01: "No confundir la integridad SHA-256 de las specs con los identificadores de objetos Git ni las firmas digitales." Son tres cosas distintas y el informe las nombra y trata por separado: (a) el hash SHA-256 que el hook calcula sobre el contenido de una spec (integridad de la declaración; formato a confirmar leyendo `.claude/hooks/spec-approval.mjs`); (b) el identificador de objeto Git (40 caracteres en SHA-1, 64 en SHA-256, según `extensions.objectFormat`); (c) la firma digital SSH (`ssh-keygen -Y`, `gpg.format=ssh`) sobre una declaración, un commit o un tag. Un PASS de una no certifica las otras.
- RN-02: "No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente." Un ítem solo es PASS con comando exacto, fecha y salida real adjuntos; el razonamiento, el silencio de errores o un CI cuyo job no ejecutó ese comando no cierran nada. Si el CI no ejecuta el comando del ítem, el CI no es evidencia de ese ítem.
- RN-03: estados permitidos por ítem, exactamente tres: NO EJECUTADO (con motivo y condición para ejecutarlo), PASS con salida (comando exacto, fecha y salida enmascarada adjuntos), FAIL (comando, fecha, salida y severidad). No existen «parcial», «asumido» ni «no verificable» como estado de cierre. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- RN-04: cada ítem de la lista a probar tiene un comando reproducible y su evidencia esperada, definidos en `## Ítems a auditar`; el resultado se compara con la evidencia esperada y cualquier desviación es FAIL.
- RN-05: toda prueba corre en copias desechables creadas con `mktemp -d` fuera del repo; el repo real solo se lee (`git grep`, `git rev-parse`, lectura de archivos). Los directorios y claves de prueba se eliminan al terminar; el script reporta la ruta si no puede borrarlos.
- RN-06: SHA-256 es el formato nativo; ninguna prueba cambia `extensions.objectFormat` del repo real. Los repos SHA-1 desechables existen solo como contraste negativo.
- RN-07: los hechos ya probados (`## Hechos ya probados`) no se tratan como pendientes; se citan con su evidencia y se reconfirman con consultas de solo lectura. Si la reconfirmación no puede ejecutarse (por ejemplo, sin token de solo lectura para `gh`), la reconfirmación queda NO EJECUTADO, el hecho conserva su evidencia previa citada y no cuenta como cierre nuevo.
- RN-08: Git 3.0 se certifica solo cuando exista una versión oficial disponible; mientras no exista, el ítem es NO EJECUTADO con esa condición. No se asume fecha ni se prueba con builds no oficiales como si fueran certificación.
- RN-09: rendimiento con exactamente tres tamaños de historial: 1.000, 10.000 y 100.000 commits, con el mismo procedimiento. Historiales sintéticos se marcan como tales.
- RN-10: ninguna evidencia incluye secretos, tokens, cookies, URLs con credenciales ni datos personales sin enmascarar; las claves de prueba se generan para la prueba y se eliminan. El secreto sintético de I-16 se genera en la prueba, no corresponde a ningún servicio y no se copia a la evidencia.
- RN-11: los scripts son idempotentes y no escriben en el repo real; solo en su `mktemp -d` y en la salida estándar. Una persona los ejecuta y entrega la salida; el developer la enmascara y la pega en el documento de evidencia.
- RN-12: ejecución por personas (`standards/01`, «Ejecución de Git»: «Git y `gh` los ejecuta una persona. Un agente prepara los comandos y revisa la salida»). Una persona (el usuario o el Tech Lead) ejecuta cada comando `git`, `gh`, `claude`, `codex`, `vercel` y `gitleaks` de esta spec, incluidos los scripts de `scripts/git-sha256/`, y entrega la salida; cada evidencia registra quién ejecutó. El developer escribe los scripts y puede comprobar su sintaxis con `bash -n <script>` sin ejecutarlos. Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).
- RN-13: plataforma (decisión del usuario, 2026-12-10). Neon queda como base de demo del template; esta spec no supone Neon ni Vercel para los derivados. Vercel aplica solo a derivados N1–N2; los derivados N3/N4 despliegan con Docker y Dokploy sobre Proxmox, y los R3/R4 usan PostgreSQL propio en Proxmox (`standards/04`, `standards/06`). I-09 (Vercel) e I-15 (Dokploy) se escriben con esa división.
- RN-14: las consultas `gh` (todas GET) las hace una persona con un token *fine-grained* de solo lectura, limitado a este repositorio y con vencimiento (S4); nunca con un token de scopes amplios (`GOVERNANCE.md` §10, hallazgo P1 de tokens de `gh`). Con el repositorio privado (D1), el token necesita acceso de lectura a él.
- RN-15: el veredicto go / no-go para SHA-256 / Git 3.0 ready lo aprueba el Tech Lead. Un FAIL que no se corrija antes de la release solo se acepta como excepción del §8 (issue `excepcion` en `mentec-governance`, aprobada por el Tech Lead, con vencimiento); esta spec no crea registros propios.

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Persona ejecutora (usuario o Tech Lead) | Ejecutar los scripts, `git`, `gh` (GET), `claude`, `codex`, `vercel`, `gitleaks`; entregar la salida | Sí | RN-12; `gh` con token de solo lectura (RN-14) |
| Tech Lead | Aprobar el go / no-go, aprobar excepciones §8, aprobar la creación del repo descartable de I-10 | Sí | `GOVERNANCE.md` §2 y §7 |
| Reviewer humano | Aprobar el PR de la fase | Sí | Distinto del autor (U3, B3); quién: `oztacen` (reviewer humano independiente) |
| Usuario | `apruebo` y firma SSH con su clave real | Sí | Solo él; ningún agente |
| Agente `spec` | Escribir esta spec | Sí | Solo `Estado: borrador` |
| Developer | Crear los archivos de las tareas de la fase; `bash -n` sobre los scripts | Sí | Spec aprobada y firmada; solo sus archivos |
| Developer | Ejecutar `git`, `gh`, los scripts, push, PR o acciones remotas | No | RN-12 |
| Developer | Usar la clave `spec_approval`, el ledger real, `record`, credenciales | No | Fuera de alcance |
| Developer | Editar hooks, agentes, `ci.yml`, gobierno, `approvals.jsonl`, firmas | No | Un defecto va a spec aparte |
| Developer | Escribir en `docs/specs/` | No | Hook del developer |
| Reviewer (agente) | Editar archivos | No | Verifica diff real, salidas adjuntas y AC; su veredicto no sustituye al reviewer humano |
| Orquestador | Marcar casillas del plan y AC | Sí | Solo marcar, con evidencia del reviewer |

## Hechos ya probados

No son pendientes. Se citan con su evidencia y una persona los reconfirma en solo lectura (RN-07, RN-12). Son antecedentes: no cierran los ítems de `## Ítems a auditar`.

| ID | Hecho | Evidencia previa | Reconfirmación de solo lectura | Salida esperada |
|---|---|---|---|---|
| HF-01 | El repo usa object format sha256 | Repo inicializado con `--object-format=sha256` | `git rev-parse --show-object-format` | `sha256` |
| HF-02 | CI completo en verde sobre SHA-256 | Run 48479787149, PR #3 de prueba (jobs `checks` y `audit`) | `gh run view 48479787149 --json conclusion,jobs --jq '.conclusion, (.jobs[]\|[.name,.conclusion])'` | `success` y cada job `success` |
| HF-03 | Push de rama a GitHub OK con commits de 64 caracteres | Push de la rama de trabajo al remoto | `git rev-parse origin/<rama> \| awk '{print length($0)}'` | `64` |
| HF-04 | Sin regex de 40 hex ni sha1 en el código | Búsqueda previa sin resultados | `git grep -nEi '\b[0-9a-f]{40}\b\|sha-?1' -- ':!package-lock.json' ':!docs/specs'` | Sin resultados (exit 1) o hallazgos listados y juzgados |
| HF-05 | gitleaks 8.30.1 lee repos SHA-256 | E0-01 del roadmap (2026-12-10, ejecutado por el usuario): positivo con secreto sintético en repo sha256 desechable, exit 1 y commit de 64 caracteres; negativo sin secreto, exit 0; 9 archivos y los commits de las ramas `docs/e0-01-*` escaneados sin hallazgos | `gitleaks version` | `8.30.1` |

## Ítems a auditar

Convención: `W=$(mktemp -d)` fuera del repo; todos los comandos en Git Bash; `R` es la raíz del repo real (solo lectura). Una persona ejecuta cada comando (RN-12). Cada ítem cierra como NO EJECUTADO, PASS con salida o FAIL (RN-03). Fase indica dónde se ejecuta.

| ID | Ítem del pedido | Comando reproducible | Evidencia esperada | Fase |
|---|---|---|---|---|
| I-01 | Referencias Git de 40 y 64 caracteres | `git init --object-format=sha256 "$W/a" && cd "$W/a" && git commit --allow-empty -m t && git rev-parse HEAD \| awk '{print length($0)}'`; contraste: `git init --object-format=sha1 "$W/b"` y mismo comando; negativo: `git rev-parse --verify "$(printf '0%.0s' $(seq 40))^{commit}"` en el repo sha256 | 64 en sha256; 40 en sha1; la referencia de 40 caracteres es rechazada en el repo sha256 (exit distinto de 0) | 1 |
| I-02 | Hooks y agentes SDD/ODD | `git grep -nEi '[0-9a-f]{40}\|sha-?1\|hash-object\|rev-parse --short\|\.length *(===\|==) *(40\|64)' -- .claude AGENTS.md CLAUDE.md docs/SETUP.md` y lectura de `.claude/agents/*.md` y `.claude/settings.json` | Sin resultados, o cada hallazgo con ruta:línea y veredicto (suposición de longitud: sí/no) | 1 |
| I-03a | Validador REV de `spec-approval.mjs`: validación sintáctica | Objetivo: comprobar que el filtro sintáctico `REV` (`.claude/hooks/spec-approval.mjs:541`, aplicado por `rev()` en :548 a los argumentos de `git log`, `show`, `diff` y `blame` del agente `product`) no impide el uso de solo lectura con identificadores SHA-256. `REV` no valida formato de objetos ni resuelve referencias: solo admite o niega el texto del argumento. `npx vitest run .claude/hooks`; en una copia del repo en `$W`, sin ejecutar `record`, para cada caso: `printf '%s' '{"agent_type":"product","tool_name":"Bash","tool_input":{"command":"git show --no-ext-diff --no-textconv <rev>"}}' \| node.exe .claude/hooks/spec-approval.mjs relay; echo "exit=$?"`. Casos: V64 (id completo de 64 de un commit existente de `$W/a`), A7 y A12 (abreviaturas de 7 y 12 caracteres de ese id), I40 (40 hex sin objeto), N64 (64 hex sin objeto), X1 (`HEAD@{1}`, caracteres fuera del patrón), X2 (`HEAD..HEAD~1`), X3 (`-p` como revisión) | Tests del hook en verde; V64, A7 y A12 admitidos (exit 0); X1 a X3 negados (exit distinto de 0); I40 y N64 se registran como admitidos o negados según la salida, sin expectativa de formato (la capa sintáctica no resuelve). Que V64, A7 o A12 sean negados es FAIL | 1 |
| I-03b | Validador REV: suposición de formato en el patrón | Lectura de `.claude/hooks/spec-approval.mjs:541` y de los tests que cubren `REV` en `.claude/hooks/spec-approval.test.mjs` (ruta:línea); con los resultados de I-03a, indicar por qué alternativa del patrón se admite cada caso | Se cita el patrón literal. Hallazgo ya observado en la revisión previa del 2026-12-10, que se conserva: la alternativa hexadecimal es `[0-9a-fA-F]{7,40}` (longitud máxima de SHA-1) y un id de 64 solo se admite por la alternativa genérica de nombres de referencia. Una suposición de longitud de 40 en el validador es FAIL con severidad propuesta; la corrección va a spec aparte con `autorizo gobierno` (este ítem no edita el hook) | 1 |
| I-03c | Resolución efectiva de referencias | En `$W/a` (sha256, I-01): `git rev-parse --verify "<rev>^{commit}"; echo "exit=$?"` para V64, A7, A12, I40 y N64; en `$W/b` (sha1): el mismo comando con el id de 40 de su `HEAD` | V64, A7 y A12 resuelven al mismo id de 64 (exit 0); I40 y N64 no resuelven (exit distinto de 0); en sha1, el id de 40 resuelve. La resolución la decide Git, no el hook | 1 |
| I-04a | Firmas SSH de aprobaciones | Clave de prueba: `ssh-keygen -t ed25519 -N '' -f "$W/k" -C test`; `printf 'approver namespaces="spec-approval" %s\n' "$(cat $W/k.pub)" > "$W/signers"`; en una copia del repo en `$W`: `node.exe .claude/hooks/spec-approval.mjs statement <spec ficticia>`; firmar con `ssh-keygen -Y sign -f "$W/k" -n spec-approval`; verificar con `ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s <sig> < <declaración>`; negativo: alterar un byte de la declaración y verificar | `Good "spec-approval" signature` con la declaración íntegra; la verificación falla con la declaración alterada | 1 |
| I-04b | Firmas SSH de commits | En repo sha256 desechable: `git config gpg.format ssh && git config user.signingkey "$W/k.pub" && git config gpg.ssh.allowedSignersFile "$W/gsigners"`; `git commit -S --allow-empty -m s && git verify-commit HEAD`; negativo: verificar contra un `allowedSignersFile` sin la clave | `Good "git" signature`; con la clave ausente, la verificación falla | 1 |
| I-04c | Firmas SSH de tags | Mismo repo: `git tag -s v-test -m t && git verify-tag v-test`; negativo: tag sin firmar con `git verify-tag` | `Good "git" signature`; el tag sin firmar falla la verificación | 1 |
| I-05 | Ledger de aprobaciones | Solo lectura del real: `node.exe -e "..."` que parsea cada línea de `docs/specs/approvals.jsonl` como JSON e imprime las claves (sin valores) y el largo de cualquier campo con aspecto de hash; en la copia desechable: `npx vitest run .claude/hooks` (cubre el ledger); no se ejecuta `record` ni se escribe el ledger real | Todas las líneas son JSON válido; ningún campo depende de 40 caracteres; tests del hook en verde en la copia; `git status` del repo real sin cambios | 1 |
| I-06a | GitHub Actions | Reconfirmar HF-02; `gh run view 48479787149 --json jobs --jq '.jobs[].steps[]\|[.name,.conclusion]'` para ver que `npm ci`, lint, test, build y audit se ejecutaron realmente (RN-02) | Jobs `checks` y `audit` en `success` y los pasos del comando auditado ejecutados, no omitidos | 2 |
| I-06b | Dependabot | `gh pr list --state all --json number,author,headRefOid --jq '.[]\|select(.author.login\|test("dependabot"))\|[.number,(.headRefOid\|length)]'`; validar `.github/dependabot.yml` como YAML | PR de Dependabot con `headRefOid` de largo 64; YAML válido. Sin PR de Dependabot visible: NO EJECUTADO con motivo | 2 |
| I-07 | GitHub CLI y API | Con token de solo lectura (RN-14): `gh repo view --json nameWithOwner,isTemplate,visibility`; `gh api repos/$REPO/commits/<sha64> --jq '.sha\|length'`; `gh api repos/$REPO/git/ref/heads/main --jq '.object.sha\|length'` (todas GET) | `64` en ambos largos; sin token de solo lectura: NO EJECUTADO | 2 |
| I-08a | Claude Code | `claude --version`; en una copia SHA-256 desechable la ejecución interactiva la hace el usuario en su terminal: `cd "$W/a" && claude` y comprobar que el hook SDD carga y bloquea una edición sin spec aprobada; el agente no lanza `claude -p` | Versión registrada; salida del hook adjunta por el usuario; sin ella, NO EJECUTADO | 2 |
| I-08b | Codex | `codex --version`; en una copia desechable, una persona ejecuta en su sesión de Codex `codex exec "run: git rev-parse HEAD"` | Versión y largo de referencia 64 en la salida; sin Codex o sin sesión: NO EJECUTADO con motivo | 2 |
| I-09 | Vercel (solo derivados N1–N2, RN-13) | `git ls-files vercel.json .vercel`; `vercel --version`; procedimiento para derivados N1–N2: tras conectar su repo, un build que imprima la longitud de `VERCEL_GIT_COMMIT_SHA` | En el template: NO EJECUTADO con motivo y procedimiento escrito para derivados N1–N2; para N3/N4 el ítem es NO APLICA (usan I-15); nunca credenciales | 2 |
| I-10 | GitHub Template y creación de derivados | `gh api repos/$REPO --jq '.is_template'` (GET, RN-14); emulación local: copiar el árbol sin `.git` a `$W/d`, `git init --object-format=sha256`, commit y `git rev-parse --show-object-format`; la creación real con `gh repo create --template` la ejecuta una persona en un repo descartable, con aprobación del Tech Lead | Valor de `is_template`; derivado local en `sha256`; el formato del derivado generado por GitHub queda NO EJECUTADO hasta que esa persona aporte `git rev-parse --show-object-format` | 2 |
| I-11 | clone, pull, push, merge, worktrees y tags | Remoto bare local: `git init --bare --object-format=sha256 "$W/r.git"`; `git push`, `git clone "$W/r.git" "$W/c"` y `git rev-parse --show-object-format`; rama + commit + `git merge --no-ff`; `git pull`; `git worktree add "$W/wt" -b w` y `git worktree list`; `git tag -a v1 -m t`, `git push --tags`, `git ls-remote "$W/r.git"`; negativo: push a un bare `--object-format=sha1` | Cada operación con exit 0; clone en `sha256`; `ls-remote` con ids de 64; push a SHA-1 rechazado | 1 |
| I-12 | Respaldo, restauración e integridad (`standards/01`: «clon espejo con `git clone --mirror`») | `git clone --mirror "$W/a" "$W/m.git" && git -C "$W/m.git" fsck --full --strict && git clone "$W/m.git" "$W/rest" && git -C "$W/rest" fsck --full --strict`; comparar `git rev-parse HEAD` y `git for-each-ref --format='%(refname) %(objectname)'` del original y del espejo; negativo: en una segunda réplica espejo desechable (`git clone --mirror "$W/a" "$W/m2.git"`), corromper un byte de un objeto suelto y ejecutar `git fsck` | `fsck` sin errores en el espejo y en la restauración; `HEAD` y referencias idénticos; formato `sha256`; el objeto corrompido es detectado por `fsck` | 1 |
| I-13 | Rendimiento 1.000, 10.000 y 100.000 | `scripts/git-sha256/bench-history.sh <N>` para N en 1000, 10000, 100000: genera historial sintético en `$W` con `git fast-import`, mide `clone`, `log`, `status`, `fsck --full` y `gc` | Tabla con `git --version`, SO, N verificado con `git rev-list --count HEAD`, tiempos, tamaño en disco y límites del método, para los tres tamaños | 2 |
| I-14 | Compatibilidad con Git 3.0 cuando exista una versión disponible para certificación | `git --version`; consulta documentada de la última versión oficial publicada; si existe una versión 3.x oficial, repetir `scripts/git-sha256/*.sh` con ella | Sin versión oficial 3.x disponible: NO EJECUTADO con esa condición (sin fecha asumida). Con ella: la misma tabla de ítems repetida, PASS con salida o FAIL | 2 |
| I-15 | Dokploy (derivados N3/N4, RN-13) | Procedimiento para derivado N3/N4: en el Dokploy del derivado, conectar su repositorio SHA-256 y desplegar a desarrollo o UAT (nunca producción); registrar el commit que muestra Dokploy en el despliegue y su largo (`printf '%s' <commit> \| wc -c`); repetir tras un segundo push. Que Dokploy soporte repositorios SHA-256 es NO VERIFICADO (`standards/01`, «Estado de verificación») | En el template: NO EJECUTADO con motivo (sin instancia de Dokploy del template) y procedimiento escrito. En un derivado: despliegue terminado y commit de 64 caracteres igual a `git rev-parse HEAD` de la rama desplegada, o FAIL | 2 |
| I-16 | gitleaks con SHA-256 (S13) | Prueba nueva de esta spec (HF-05 es antecedente, no la cierra): `gitleaks version` (esperado 8.30.1; con otra versión se registra y se usa el subcomando equivalente que indique su ayuda); en un repo sha256 desechable: `git init --object-format=sha256 "$W/g"`, commit limpio y `gitleaks git --no-banner --redact -v "$W/g"; echo "exit=$?"`; negativo: commit de un archivo con un secreto sintético generado en la prueba (RN-10) y repetir; además `gitleaks dir --no-banner --redact "$W/g"; echo "exit=$?"` sobre el árbol | Repo limpio: exit 0 en `git` y `dir`; con el secreto sintético: exit distinto de 0 y el hallazgo de `gitleaks git` cita un commit de 64 caracteres, con el secreto redactado. Sin gitleaks instalado: NO EJECUTADO con motivo | 1 |

## Diseño y dependencias

Sin código de aplicación, sin UI, sin dependencias nuevas del proyecto. Scripts Bash en `scripts/git-sha256/` (no son `scripts/db-*`: no sensibles) y documentos.

Reutilización: `.claude/hooks/spec-approval.mjs`, `.claude/hooks/spec-approval.test.mjs`, `.claude/agents/*.md` y `.claude/settings.json` (solo lectura), `.github/workflows/ci.yml` (solo lectura), `docs/specs/approvals.jsonl` (solo lectura de formato). No existen scripts previos de auditoría.

| Fase | Archivo | Origen |
|---|---|---|
| 1 | `scripts/git-sha256/audit-refs.sh` | nuevo (I-01 a I-03) |
| 1 | `scripts/git-sha256/check-signatures.sh` | nuevo (I-04a, I-04b, I-04c, I-05) |
| 1 | `scripts/git-sha256/git-ops.sh` | nuevo (I-11, I-12, I-16) |
| 1 | `docs/evidence/template-v0-sha256-refs-hooks.md` | nuevo (salidas I-01 a I-03 y HF-01, HF-04) |
| 1 | `docs/evidence/template-v0-sha256-signatures-ledger.md` | nuevo (salidas I-04 e I-05) |
| 1 | `docs/evidence/template-v0-sha256-vcs-ops.md` | nuevo (salidas I-11, I-12, I-16 y HF-05) |
| 1 | `docs/security/sha256-readiness.md` | nuevo (informe; estado por ítem de Fase 1) |
| 2 | `scripts/git-sha256/bench-history.sh` | nuevo (I-13) |
| 2 | `docs/evidence/template-v0-sha256-performance.md` | nuevo |
| 2 | `docs/evidence/template-v0-sha256-external.md` | nuevo (I-06 a I-10, I-14, I-15, HF-02, HF-03) |
| 2 | `docs/security/sha256-readiness.md` | existente (informe final) |

Herramientas que usa la persona ejecutora: `git` con `--object-format=sha256`, `ssh-keygen`, `node.exe`, `npx vitest`, `gitleaks` (I-16); opcionales según ítem: `gh` con token de solo lectura (RN-14), `claude`, `codex`, `vercel` (solo procedimiento N1–N2), Dokploy del derivado (I-15).

## Contratos y datos

Formato de evidencia por ítem (cada documento de evidencia): ID · comando exacto · salida enmascarada · estado (NO EJECUTADO / PASS con salida / FAIL) · entorno (`git --version`, SO) · fecha · quién ejecutó (persona). Un estado PASS sin comando, fecha y salida adjunta es inválido (RN-02, RN-03).

Tabla del informe `docs/security/sha256-readiness.md`:

| Columna | Valores |
|---|---|
| ID | I-01 a I-16 (I-03 en I-03a, I-03b, I-03c), HF-01 a HF-05 |
| Ítem | Texto del pedido o del gobierno |
| Comando | Referencia al documento de evidencia |
| Estado | NO EJECUTADO / PASS con salida / FAIL |
| Motivo o condición | Obligatorio si NO EJECUTADO; qué falta para ejecutarlo |
| Severidad y bloquea release | Solo para FAIL (propuesta; la confirma el Tech Lead) |
| Procedimiento para derivados | Para ítems que exigen servicios propios, indicando N1–N2 (Vercel) o N3/N4 (Dokploy) |

El informe incluye además una sección fija «Tres cosas distintas» (RN-01) que define integridad SHA-256 de specs, identificadores de objeto Git y firmas digitales, con el comando que prueba cada una, y la tabla de equivalencia con estados de evidencia de `GOVERNANCE.md` §9.

## No funcionales

- Reproducibilidad: toda medición registra `git --version`, SO, tamaño del historial, comando, tiempos, fecha y quién ejecutó; mismo procedimiento para los tres tamaños.
- Recursos: 100.000 commits exige espacio en disco y tiempo; el script comprueba el espacio libre antes de generar y aborta con mensaje si no alcanza; no se reduce el tamaño sin declararlo.
- Privacidad: RN-10.
- Idioma: documentación en español; nombres de archivos en inglés.

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| Script escribe fuera de su `mktemp -d` | Reviewer sobre diff real y `git status` del repo real (ejecutado por una persona) | BLOQUEADO | Revertir el script; limpiar el directorio reportado |
| Un agente ejecuta `git`, `gh` o una acción remota | Reviewer sobre la evidencia (campo «quién ejecutó») y el registro de la sesión | BLOQUEADO; el Tech Lead decide si se registra como incidente S11 | Repetir la ejecución por una persona |
| Se usa la clave `spec_approval` o el ledger real | Reviewer sobre comandos y evidencia | BLOQUEADO; rotar la clave si se expuso (acción del usuario) | Rehacer con clave de prueba |
| Un ítem se cierra sin comando, fecha y salida | AC-02, AC-03 | BLOQUEADO (RN-02) | Ejecutar y adjuntar, o dejar NO EJECUTADO |
| Se confunde hash de spec, id de objeto Git o firma | AC-04 | OBSERVACIÓN | Reescribir según RN-01 |
| Hallazgo FAIL en hook, agente o validador REV | Comando y salida del ítem | Se registra con severidad y bloqueo de release; no se edita nada | Spec aparte con `autorizo gobierno`, o excepción §8 aprobada por el Tech Lead |
| Historial sintético falsea el rendimiento | Registro de método y límites | Se marca sintético | Repetir con historial real de un derivado |
| Claves de prueba, secreto sintético o directorios quedan en disco | `ls` de la ruta reportada | El script los elimina; si falla, reporta ruta | La persona ejecutora los elimina |
| Evidencia expone secretos | Revisión del reviewer | Se retira y enmascara | Reescribir; si fue publicada, incidente S11 en `mentec-governance` y rotación del secreto (Tech Lead) |
| `gh` sin token de solo lectura o servicio sin cuenta | Fallo de autenticación | Ítem NO EJECUTADO con motivo; no se piden ni usan credenciales | Una persona del derivado ejecuta el procedimiento |

## Criterios de aceptación

### Fase 1

La numeración se conserva; los AC añadidos llevan números nuevos al final (AC-24).

- [ ] AC-01 (RN-04) Dado `docs/security/sha256-readiness.md`, cuando se lee, entonces cada ítem I-01, I-02, I-03a, I-03b, I-03c, I-04a, I-04b, I-04c, I-05, I-11, I-12 e I-16 tiene fila con comando reproducible, evidencia esperada y estado NO EJECUTADO, PASS con salida o FAIL; ningún otro estado aparece.
- [ ] AC-02 (RN-02, RN-03, RN-12, negativo) Dado una fila en PASS, entonces el documento de evidencia contiene el comando exacto, la fecha, la salida real enmascarada y quién la ejecutó (una persona); una fila sin comando, fecha y salida adjunta no puede estar en PASS, y una ejecución atribuida a un agente no cuenta.
- [ ] AC-03 (RN-02, negativo) Dado cualquier ítem cuyo único respaldo sea razonamiento, ausencia de errores reportados o un CI cuyo job no ejecutó el comando, entonces su estado es NO EJECUTADO, nunca PASS.
- [ ] AC-04 (RN-01, negativo) Dado el informe, entonces contiene la sección «Tres cosas distintas» con el hash SHA-256 de specs, el identificador de objeto Git y la firma digital definidos por separado, y ninguna fila usa «SHA-256» o «firma» para referirse a una de las otras dos; el reviewer lo verifica leyendo el informe.
- [ ] AC-05 (RN-01, RN-02) Dado la lista de reglas textuales del usuario, entonces el informe cita literalmente «No confundir la integridad SHA-256 de las specs con los identificadores de objetos Git ni las firmas digitales.» y «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»
- [ ] AC-06 (RN-07) Dado HF-01, HF-04 y HF-05, cuando una persona los reconfirma con sus comandos de solo lectura, entonces la salida se adjunta y coincide con la esperada, o la reconfirmación figura NO EJECUTADO con motivo y el hecho conserva su evidencia previa citada.
- [ ] AC-07 (I-01) Dado un repo sha256 y uno sha1 desechables, entonces `HEAD` mide 64 y 40 respectivamente y una referencia de 40 caracteres es rechazada en el repo sha256; su aceptación indebida es FAIL.
- [ ] AC-08 (I-02, I-03a, I-03b, I-03c) Dado hooks, agentes, `settings.json` y el validador REV, entonces el informe lista ruta:línea del validador y su patrón, cada uso de longitud o formato de hash con veredicto, o «sin resultados» con la búsqueda exacta, y el resultado de `npx vitest run .claude/hooks`; trata por separado la validación sintáctica (I-03a, salida de `relay` por caso), la suposición de formato del patrón (I-03b, con el hallazgo de `{7,40}` conservado) y la resolución efectiva por Git (I-03c, salida de `rev-parse --verify` por caso); la negación de un id de 64 o de una abreviatura válida es FAIL; los archivos auditados no cambian.
- [ ] AC-09 (I-04a, I-04b, I-04c) Dado claves de prueba generadas en `$W`, entonces la firma de una declaración ficticia, de un commit y de un tag verifica con su `allowedSignersFile`, y cada negativo (declaración alterada, clave ausente, tag sin firmar) falla la verificación.
- [ ] AC-10 (I-05) Dado el ledger real, entonces solo se lee (todas las líneas parsean como JSON, sin dependencia de 40 caracteres) y el ciclo de pruebas del hook corre en la copia; `docs/specs/approvals.jsonl` real y `~/.claude/spec-allowed-signers` no cambian.
- [ ] AC-11 (I-11) Dado un bare sha256 local, entonces push, clone, merge, pull, worktree y tags terminan con exit 0, el clone es sha256, `ls-remote` lista ids de 64 y el push a un bare sha1 es rechazado.
- [ ] AC-12 (I-12) Dado un espejo creado con `git clone --mirror` del repo desechable y una restauración clonada desde él, entonces `git fsck --full --strict` no reporta errores en ninguno de los dos, `HEAD` y las referencias coinciden con el original, el formato es sha256 y un objeto corrompido a propósito en una segunda réplica espejo es detectado por `fsck`. La evidencia no usa `git bundle` ni copia de directorio como respaldo.
- [ ] AC-13 (RN-05, RN-11, negativo) Dado el diff y el repo real tras la fase, entonces `git status`, ejecutado por una persona, solo muestra los siete archivos de Fase 1, no hay cambios en hooks, agentes, gobierno, `ci.yml`, ledger ni firmas, y los `mktemp -d`, claves de prueba y el secreto sintético fueron eliminados o reportados.
- [ ] AC-14 (RN-10, privacidad) Dado todos los documentos de la fase, entonces no incluyen secretos, tokens, cookies, URLs con credenciales, el secreto sintético de I-16 sin redactar ni la clave `spec_approval`.
- [ ] AC-24 (I-16, S13, negativo) Dado gitleaks y un repo sha256 desechable, cuando una persona ejecuta `gitleaks git` (8.30.1) sobre el repo limpio y después sobre el mismo repo con un commit que contiene un secreto sintético, entonces el primero termina con exit 0 y el segundo con exit distinto de 0 citando un commit de 64 caracteres y el secreto redactado; si el segundo no detecta el secreto o no puede leer el commit SHA-256, el ítem es FAIL; sin gitleaks instalado, NO EJECUTADO con motivo.

### Fase 2

- [ ] AC-15 (RN-04) Dado el informe, entonces I-06a, I-06b, I-07, I-08a, I-08b, I-09, I-10, I-13, I-14 e I-15 tienen fila con comando, evidencia esperada y uno de los tres estados.
- [ ] AC-16 (RN-02, RN-07) Dado HF-02 y HF-03, entonces una persona los reconfirma con salida adjunta (jobs `checks` y `audit` en `success`, `headRefOid` de 64), y el reviewer comprueba con los pasos del job que el comando auditado se ejecutó realmente; si el job no lo ejecutó, no cuenta como evidencia de ese ítem.
- [ ] AC-17 (RN-06, RN-12, negativo) Dado un ítem que exige credenciales, un servicio provisionado o una acción remota (Claude Code, Codex, Vercel, Dokploy, creación real de derivado, `gh` sin token de solo lectura), entonces figura NO EJECUTADO con motivo y procedimiento para el derivado, sin pedir ni usar credenciales y sin que un agente lo ejecute.
- [ ] AC-18 (I-10, negativo) Dado GitHub Template, entonces el formato de objetos de un derivado generado por GitHub no se afirma sin su `git rev-parse --show-object-format`; sin esa salida, aportada por la persona que lo creó, el ítem queda NO EJECUTADO.
- [ ] AC-19 (I-13, RN-09) Dado `bench-history.sh` con 1000, 10000 y 100000, entonces la evidencia contiene, para los tres tamaños, `git --version`, SO, el conteo verificado con `git rev-list --count HEAD`, tiempos de `clone`, `log`, `status`, `fsck --full` y `gc`, tamaño en disco y los límites del método; un tamaño no medido figura NO EJECUTADO con motivo y no se estima.
- [ ] AC-20 (I-14, RN-08, negativo) Dado Git 3.0, cuando no existe una versión oficial 3.x disponible, entonces I-14 es NO EJECUTADO con la condición «cuando exista una versión disponible para certificación», sin fecha asumida; si existe, se repite la suite con esa versión y cada ítem lleva su estado.
- [ ] AC-21 (RN-03, RN-15) Dado cada FAIL de ambas fases, entonces el informe incluye severidad propuesta, si bloquea la release y la spec responsable de la corrección o la referencia a la excepción §8 que lo acepta; ningún FAIL se corrige editando hooks, agentes o gobierno en esta spec.
- [ ] AC-22 (RN-01, RN-02, RN-15) Dado el informe final, entonces mantiene la sección «Tres cosas distintas» y las dos reglas textuales, e incluye el veredicto go / no-go propuesto para SHA-256 / Git 3.0 ready, marcado «pendiente de aprobación del Tech Lead».
- [ ] AC-23 (alcance, negativo) Dado el diff y el repo real tras la fase, entonces solo cambian los archivos de Fase 2, `git status` está limpio salvo ellos, no hay escritura remota, y los directorios y claves de prueba fueron eliminados o reportados.
- [ ] AC-25 (I-09, I-15, RN-13) Dado el informe final, entonces I-09 (Vercel) se declara solo para derivados N1–N2 y NO APLICA a N3/N4, e I-15 (Dokploy) documenta el procedimiento para derivados N3/N4 con el resultado esperado (commit de 64 caracteres igual al de la rama desplegada); ninguno figura en PASS sin la salida de un despliegue real a desarrollo o UAT.

## Trazabilidad

| RN | Ítems | AC | Prueba |
|---|---|---|---|
| RN-01 | Sección «Tres cosas distintas», I-03, I-04 | AC-04, AC-05, AC-22 | Lectura del reviewer |
| RN-02 | Todos | AC-02, AC-03, AC-05, AC-16, AC-22 | Comando, fecha y salida adjuntos en cada documento de evidencia |
| RN-03 | Todos | AC-01, AC-02, AC-15, AC-21 | Lectura del reviewer |
| RN-04 | I-01 a I-16 | AC-01, AC-15 | Comando y evidencia esperada por ítem |
| RN-05, RN-11 | Scripts | AC-13, AC-23 | `git status` del repo real (persona) y revisión del diff |
| RN-06 | I-08 a I-10 | AC-17, AC-18 | Lectura del reviewer |
| RN-07 | HF-01 a HF-05 | AC-06, AC-16 | Reconfirmaciones de solo lectura |
| RN-08 | I-14 | AC-20 | `git --version` y consulta de versión oficial |
| RN-09 | I-13 | AC-19 | `bench-history.sh` |
| RN-10 | Evidencia, I-16 | AC-14, AC-24 | Revisión del reviewer |
| RN-12 | Todos | AC-02, AC-13, AC-17 | Campo «quién ejecutó» de cada evidencia |
| RN-13 | I-09, I-15 | AC-25 | Lectura del reviewer |
| RN-14 | I-06, I-07, I-10, HF-02 | AC-16, AC-17 | Lectura del reviewer |
| RN-15 | Veredicto y FAIL | AC-21, AC-22 | Lectura del reviewer |

## Matriz de pruebas

| Cambio | Unit | Integración | E2E / manual | Seguridad | Migración / rollback |
|---|---|---|---|---|---|
| Scripts de Fase 1 | `npx vitest run .claude/hooks` solo como ejecución de lo existente | Los propios scripts sobre repos desechables, ejecutados por una persona | Firma real con la clave del usuario: no se hace aquí | Obligatoria: negativos de AC-02, AC-03, AC-09, AC-13, AC-24 | Eliminar los directorios desechables y revertir commit |
| Informe y evidencia | No | No | Lectura del reviewer | Sin secretos (AC-14) | Revertir commit |
| `bench-history.sh` | No | Tres tamaños, ejecutados por una persona | No | Sin escritura fuera de `mktemp -d` (AC-23) | Eliminar los directorios desechables |
| Ítems externos | No | Solo con sesiones o tokens de solo lectura de una persona, o del derivado | Manual del usuario (I-08a); despliegue del derivado (I-15) | Sin credenciales (AC-17) | No aplica |

## Gobierno afectado por fase

Esta sección no la lee el hook (su título no es `## Cambios de gobierno` ni `## Archivos sensibles`). La spec no modifica archivos de gobierno ni rutas sensibles; solo los lee.

| Archivo | Uso | Edición |
|---|---|---|
| `.claude/hooks/spec-approval.mjs` | Lectura: validador REV, hash, ledger | No |
| `.claude/hooks/spec-approval.test.mjs` | Ejecución de `npx vitest run .claude/hooks` | No |
| `.claude/agents/*.md` y `.claude/settings.json` | Lectura: suposiciones de formato de hash | No |
| `.github/workflows/ci.yml` | Lectura: pasos ejecutados por el CI | No |
| `docs/specs/approvals.jsonl` | Lectura del formato | No (nunca editable por un agente) |

## Rama y PR

Cada fase es una tarea del roadmap (`docs/ROADMAP-template-v0.md`, E2-01): una fase = una tarea = una rama = un PR (`standards/01`). T1–T7 son subtareas dentro del PR de su fase. Si la tarea se carga en Linear con otro identificador, ese identificador reemplaza a `E2-01-F1`/`E2-01-F2` en la rama y el título.

| Fase | Rama | Título del PR |
|---|---|---|
| 1 | `security/e2-01-f1-sha256-ready` | `[E2-01-F1] Auditoría local de SHA-256: referencias, firmas, operaciones Git, respaldo y gitleaks` |
| 2 | `security/e2-01-f2-sha256-ready` | `[E2-01-F2] Auditoría SHA-256: rendimiento, integraciones externas, Dokploy y Git 3.0` |

- La rama nace de `main` actualizada después del merge de la anterior.
- Cuerpo del PR en 3 secciones: **qué cambia** (archivos de la fase) · **cómo se probó** (por ítem: comando, fecha, salida y quién ejecutó, o NO EJECUTADO con motivo) · **riesgos o pendientes** (FAIL, NO EJECUTADO, excepciones §8 solicitadas).
- Merge solo con aprobación de un reviewer humano distinto del autor (U3, B3) y CI en verde. El veredicto del agente reviewer no sustituye esa aprobación.

## Plan de tareas

### Fase 1
- [ ] T1 — Referencias de 40/64 caracteres, búsqueda de suposiciones de formato en hooks y agentes y validador REV; reconfirmación de HF-01 y HF-04 · archivos: `scripts/git-sha256/audit-refs.sh`, `docs/evidence/template-v0-sha256-refs-hooks.md` · depende de: — · paralelo
- [ ] T2 — Firmas SSH de aprobaciones, commits y tags con claves de prueba, y lectura del ledger · archivos: `scripts/git-sha256/check-signatures.sh`, `docs/evidence/template-v0-sha256-signatures-ledger.md` · depende de: — · paralelo
- [ ] T3 — clone, pull, push, merge, worktrees, tags, respaldo con `git clone --mirror`, restauración, integridad y gitleaks sobre repos desechables; reconfirmación de HF-05 · archivos: `scripts/git-sha256/git-ops.sh`, `docs/evidence/template-v0-sha256-vcs-ops.md` · depende de: — · paralelo
- [ ] T4 — Informe de Fase 1: tabla por ítem, sección «Tres cosas distintas», reglas textuales, FAIL con severidad · archivos: `docs/security/sha256-readiness.md` · depende de: T1, T2, T3 · secuencial

Fase 1: 4 subtareas, 7 archivos, una rama y un PR. T1, T2 y T3 son disjuntas y paralelas; T4 cierra en secuencia. En cada subtarea el developer escribe el script y una persona lo ejecuta y entrega la salida (RN-12).

### Fase 2
- [ ] T5 — Rendimiento con 1.000, 10.000 y 100.000 commits · archivos: `scripts/git-sha256/bench-history.sh`, `docs/evidence/template-v0-sha256-performance.md` · depende de: Fase 1 cerrada · paralelo
- [ ] T6 — Ítems externos (Actions, Dependabot, `gh`, Claude Code, Codex, Vercel para N1–N2, Dokploy para N3/N4, GitHub Template), reconfirmación de HF-02 y HF-03 e I-14 (Git 3.0) · archivos: `docs/evidence/template-v0-sha256-external.md` · depende de: Fase 1 cerrada · paralelo
- [ ] T7 — Informe final: ítems de Fase 2, veredicto go / no-go propuesto para el Tech Lead, procedimientos para derivados · archivos: `docs/security/sha256-readiness.md` · depende de: T5, T6 · secuencial

Fase 2: 3 subtareas, 4 archivos (el informe lo toca T7 tras la Fase 1), una rama y un PR. Se aprueba aparte cambiando `Fase actual` (spec en borrador, nueva aprobación y firma).

## Comandos exactos del usuario

Los ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía; el agente los prepara y lee la salida que la persona le entrega.

1. Aprobación funcional de la fase actual, en el chat:

```
apruebo docs/specs/template-v0-sha256-ready.md
```

2. Firma externa: en Git Bash (no PowerShell), desde la raíz del repo, el comando exacto que imprime el hook tras `apruebo`. Forma, para esta spec:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-sha256-ready.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-sha256-ready.md.sig && echo "Firma verificada: docs/specs/template-v0-sha256-ready.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-sha256-ready.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. `autorizo gobierno docs/specs/template-v0-sha256-ready.md` y su `.gov.sig`: no se necesitan (sin rutas de gobierno).

4. Rama de la fase (Fase 1; en Fase 2 cambia el nombre según `## Rama y PR`), tras verificar `0 0` (U7):

```bash
git switch main && git pull --ff-only && git switch -c security/e2-01-f1-sha256-ready
```

5. Ejecución de los scripts de la fase, en Git Bash desde la raíz del repo; la salida se entrega completa al developer, que la enmascara:

```bash
bash scripts/git-sha256/audit-refs.sh 2>&1 | tee "$(mktemp)"
bash scripts/git-sha256/check-signatures.sh 2>&1 | tee "$(mktemp)"
bash scripts/git-sha256/git-ops.sh 2>&1 | tee "$(mktemp)"
```

   Fase 2: `bash scripts/git-sha256/bench-history.sh 1000` (y `10000`, `100000`), más las consultas GET de I-06, I-07, I-10 y HF-02/HF-03 con el token de solo lectura de RN-14.

6. Ejecuciones con cuenta o servicio propio (I-08a, I-08b, I-09 en un derivado N1–N2, I-15 en un derivado N3/N4, I-10 con `gh repo create --template` en un repo descartable aprobado por el Tech Lead): las hace una persona y aporta la salida; esta spec no las autoriza por sí misma.

7. Commit, push y PR de la fase, con los archivos de la fase listados uno por uno (nunca `git add -A` ni `git add .`):

```bash
git add <archivos de la fase>
git commit -m "test(sha256): audit local SHA-256 readiness (phase 1)"
git push -u origin security/e2-01-f1-sha256-ready
gh pr create --base main --title "[E2-01-F1] Auditoría local de SHA-256: referencias, firmas, operaciones Git, respaldo y gitleaks" --body-file <archivo con qué cambia · cómo se probó · riesgos o pendientes>
```

8. Para la Fase 2: cambiar `Fase actual` a `Fase 2` (agente `spec`, en borrador) y repetir los pasos 1, 2, 4, 5, 6 y 7 con la rama y el título de la Fase 2.

## Preguntas abiertas

- Q1. Resuelta por RN-13: Vercel solo para derivados N1–N2; en el template I-09 queda NO EJECUTADO con procedimiento (D9 del roadmap sigue siendo el registro de la decisión).
- Q2. ¿Quién crea y usa el token *fine-grained* de solo lectura (RN-14) para las consultas GET de I-06, I-07, I-10 y la reconfirmación de HF-02/HF-03? Sin él esas filas quedan NO EJECUTADO.
- Q3. RESUELTA 2026-12-10 (lectura del hook): `REV` no se exporta; se ejerce con el modo `relay` del hook y `agent_type: "product"`, como hacen sus tests (`productBash` en `.claude/hooks/spec-approval.test.mjs`), en una copia desechable y sin ejecutar `record` (I-03a).
- Q4. ¿Dónde se ejecutan las pruebas de 100.000 commits (disco y tiempo disponibles) y se acepta que se midan solo con historial sintético? (D10 del roadmap.)
- Q5. Reviewer humano: ¿quién aprueba el PR de cada fase (distinto del autor, U3)? RESUELTA 2026-12-10: `oztacen`, reviewer humano independiente (EXC-005 cerrada el 2026-12-10).
- Q6. ¿Hay un derivado N3/N4 con Dokploy disponible para ejecutar I-15, o queda NO EJECUTADO con procedimiento hasta el primer derivado?

## Definition of Done

AC de la fase con evidencia en el veredicto del agente reviewer y PR aprobado por un reviewer humano distinto del autor (U3, B3); quién: `oztacen` (reviewer humano independiente). Cada ítem de la fase con estado NO EJECUTADO (con motivo), PASS con comando, fecha y salida, o FAIL; ningún cierre por razonamiento, ausencia de errores o CI que no lo ejecutó. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO. Toda ejecución de `git`, `gh` y de los scripts la hizo una persona (RN-12). Rama y PR según `## Rama y PR`. Fase 1: diff limitado a los siete archivos de su lista. Fase 2: diff limitado a los cuatro archivos de su lista, rendimiento medido con los tres tamaños o NO EJECUTADO con motivo, y Git 3.0 condicionado a una versión disponible. El go / no-go final lo aprueba el Tech Lead. El PR de cada fase puede declarar «UAT no aplicable» solo si cumple `docs/SETUP.md` («Obligatoriedad y UAT no aplicable»): no cambia comportamiento funcional visible de la aplicación; ante duda, el gate funcional es obligatorio.
