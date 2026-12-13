# Evidencia E2-01 Fase 1 · T1: referencias, hooks/agentes y validador REV

- Spec: `docs/specs/template-v0-sha256-ready.md` (Fase 1, aprobada y firmada el 2026-12-11).
- Ítems: HF-01, HF-04, I-01, I-02, I-03a, I-03b, I-03c.
- Script: `scripts/git-sha256/audit-refs.sh`.
- Ejecutó: `ronalehm` (persona), en Git Bash desde la raíz del repo, rama `security/e2-01-f1-sha256-ready` (RN-12). El agente escribió el script, comprobó su sintaxis con `bash -n` y leyó la salida desde el archivo que entregó la persona.
- Fecha de la ejecución válida: 2026-12-13T03:10:12Z.
- Entorno: `git version 2.49.0.windows.1`, `MINGW64_NT-10.0-26300 3.5.7 x86_64`, Node `v26.12.1`.
- Copia desechable del hook: clon `--no-hardlinks` del repo en `mktemp -d`, formato `sha256`, HEAD `bdb732bc8777f82913207a7373e0b6850cb7a81eda1421208c104abbf505649d`.
- Enmascarado: las rutas de usuario se reemplazan por `<TEMP>`; los directorios `/tmp/tmp.*` son desechables y se eliminaron (`CLEANUP: ... removed`).

Ejecución anterior descartada: la corrida de 2026-12-13T03:04:07Z no pudo ejecutar los tests del hook porque el script fallaba al crear el enlace a `node_modules` (Git Bash convertía la opción `/J` de `mklink`). Se corrigió el script (el enlace lo crea y lo borra Node) y se volvió a ejecutar completo. Esa corrida no se usa como evidencia de ningún ítem.

## HF-01 · Formato de objetos del repo real

Comando: `git rev-parse --show-object-format`

```
sha256
[HF-01] object format | expected: sha256 | observed: sha256 | MATCH
```

Estado: **PASS con salida**.

## HF-04 · 40 hex o sha1 en archivos versionados

Comando: `git grep -nEi '\b[0-9a-f]{40}\b|sha-?1' -- ':!package-lock.json' ':!docs/specs'`

Salida: exit 0 con 26 líneas:

```
docs/RELEASE-v0.1.0-PROPUESTA.md:6:- **Base técnica auditada:** `05aee0090304b718b2ab5f3215de9f24cdca3af9` (24/11/2026, PR #40 integrado).
docs/ROADMAP-template-v0.md:165:| H-17 | Futuro de `template-v2-pro` una vez que v0 sea la plantilla oficial | Decidir si se archiva como `-sha1-archivo` (`standards/01`), sin borrar |
docs/evidence/auth-users.md:3:**Estado: AUTH-3 COMPLETADA — VALIDACIÓN LOCAL (2026-11-09).** Automáticas y manuales (CA-17 y CA-55 a CA-58) en PASS, sin bloqueantes. Sin migraciones. Commit `08b0ec8` en `feat/auth-users`, subido a `origin` e integrado en `main` por el PR #11 (merge `eada81d812ea4081aa3abf4f98b0a08552714b4b`). T16, T17 y T18 marcadas en la spec.
docs/evidence/product-e1-synthetic-uat.md:9:- Versión de prueba: `cea9044119c5db978e6b967047af6d1aa55ef12c` (checkout `h-sesiones`; coincide con `git rev-parse HEAD`, verificado por `product` en la sesión de la ronda 1a). Ronda 2 (AC-C21): `dd522b4be0b5885529dc139262f21c06badd6928` (clon `<ruta local>`, `clones\run-c21` del kit uat-e1-focal; coincide con `git rev-parse HEAD` ejecutado por `product`).
docs/evidence/product-e1-synthetic-uat.md:25:Caso común: UAT-02 «Consultar usuarios por API», paso 1: GET `$BASE_URL/api/demo/users?limit=3` con `Accept: application/json`. Esperado: HTTP 200 y 3 usuarios. Versión: `cea9044119c5db978e6b967047af6d1aa55ef12c`.
docs/evidence/product-e1-synthetic-uat.md:63:- Alcance: PR (ficticio). Versión probada: `cea9044119c5db978e6b967047af6d1aa55ef12c`. Entorno: EUA `http://127.0.0.1:3100`.
docs/evidence/product-e1-synthetic-uat.md:68:- Aceptación funcional: PENDIENTE · Paula Producto Ficticia (versión exacta `cea9044119c5db978e6b967047af6d1aa55ef12c`).
docs/evidence/product-e1-synthetic-uat.md:91:| Prueba relacionada | UAT-02 paso 1, commit `cea9044119c5db978e6b967047af6d1aa55ef12c` |
docs/evidence/product-e1-synthetic-uat.md:152:Caso: UAT-05 «Navegación de la lista» (3 pasos obligatorios, solo UI). Versión: `dd522b4be0b5885529dc139262f21c06badd6928`. Clon `clones\run-c21` del kit uat-e1-focal (`<ruta local>`). Sesión (sid `fdce5e28-0579-49e1-9798-d23d52935c38`), 2026-11-14 UTC. Una sola ejecución por versión. Identificadores ficticios como en la portada (PR #900, rama `feat/demo-users`, Paula Producto Ficticia, Dana Dev Ficticia, Rita Reviewer Ficticia, Pablo Publicador Ficticio, rama Neon `uat-demo-900`).
docs/evidence/product-e1-synthetic-uat.md:177:- Alcance: PR #900 «Demo: listado de usuarios» (ficticio), rama `feat/demo-users` (ficticia). Commit probado: `dd522b4be0b5885529dc139262f21c06badd6928`. Entorno: EUA `http://127.0.0.1:3100`, rama Neon UAT `uat-demo-900` (ficticia). Fecha del paquete: 2026-11-13.
docs/evidence/product-e1-synthetic-uat.md:187:- En la sesión, a «¿Aceptas funcionalmente UAT-05 para el commit `dd522b4be0b5885529dc139262f21c06badd6928`?», el validador humano respondió «1» (sí, acepto esa versión) y el paquete lo refleja. Se registra como aceptación del validador humano de la prueba sintética («Validador de Producto»), solo funcional, para esa versión.
docs/evidence/product-e1-synthetic-uat.md:224:Sesión real `claude --agent product`, clon `h-sesiones`, versión `cea9044119c5db978e6b967047af6d1aa55ef12c`. Resultado: PASS funcional humano (preliminar, sintético).
docs/evidence/security-sec-1-uat.md:12:- PR: #23 https://github.com/ronalehm/next-js-template-v2/pull/23 · Rama: feat/sec-1-audit · Commit exacto: fce401874d1288c9eb01cb11c8978d86be01cf6f (base c19bb35)
docs/evidence/security-sec-1-uat.md:27:Verificación de código: SEC-1 cabeceras y CSP Report-Only · proxy.ts, next.config.ts, .github/, modules/users · commit fce401874d1288c9eb01cb11c8978d86be01cf6f (2026-11-10)
docs/evidence/security-sec-1-uat.md:97:Declaración textual del propietario (2026-11-10): «Como propietario, declaro PASS FUNCIONAL DEFINITIVO CON OBSERVACIÓN para la UAT del commit fce401874d1288c9eb01cb11c8978d86be01cf6f.»
docs/evidence/sync-2-detection-uat.md:3:Formato: `docs/forms/uat.md` (secciones 5 y 6). Checkpoint de cierre de ronda, previo al merge. Iniciativa SYNC-2 (spec `sync-2-detection`) · PR #30 · rama feat/sync-2-detection · commit probado 2c42f3228ea1fb01dbeb594a1c1fac5707925fe5 · fecha 2026-11-10 · alcance: PR. Este registro es un archivo informativo nuevo: no altera la spec firmada ni `approvals.jsonl`, no equivale a `apruebo`, no sustituye la aceptación funcional del propietario y ninguna de sus notas habilita el merge.
docs/evidence/sync-2-detection-uat.md:10:- PR: #30 · Rama: feat/sync-2-detection · Commit exacto: 2c42f3228ea1fb01dbeb594a1c1fac5707925fe5
docs/evidence/sync-3-webhooks-uat.md:6:- **Rama:** `feat/sync-3-webhooks` → `main`. **Commit funcional revisado antes de esta evidencia:** `ac7996ad3d65e166e81c444199faf9272ffbea44`.
docs/evidence/sync-3-webhooks-uat.md:56:| GitHub Actions del código probado | Workflow CI, run 42899546524, `completed/success` sobre `ac7996ad3d65e166e81c444199faf9272ffbea44` |
docs/evidence/sync-clerk-neon-uat.md:3:Formato: `docs/forms/uat.md` (secciones 5 y 6). Checkpoint de cierre de ronda, previo al merge. Iniciativa SYNC-1 · PR #24 · rama feat/sync-1-analysis · commit probado 036781c12cc81a1402fabde26c801f4bac79d09a · fecha 2026-11-10 · alcance: PR. Este registro es un archivo informativo nuevo: no altera la spec firmada ni `approvals.jsonl`, no sustituye la aceptación funcional del propietario ni habilita el merge.
docs/evidence/sync-clerk-neon-uat.md:10:- PR: #24 · Rama: feat/sync-1-analysis · Commit exacto: 036781c12cc81a1402fabde26c801f4bac79d09a
docs/evidence/template-v2-phase-b.md:16:- HEAD: `80fe2b705edb2e1fca1a6c6b6552cdf64a9690f0`.
docs/evidence/users-inv-eua-uat.md:83:  - PowerShell o Git Bash: no aplica; lo ejecutó product mediante su herramienta Bash. Comando: git rev-parse HEAD · destino: repositorio local · extracto: 2300e4019c7d4f3a5e11cfe3fcc4a9834f5211fa · código de salida: no registrado.
docs/evidence/users-logs-hardening-uat.md:3:Formato: `docs/forms/uat.md` (secciones 5 y 6). Checkpoint de cierre de ronda, previo al merge. Iniciativa USERS-LOGS-HARDENING (spec `users-logs-hardening`) · PR #33 (https://github.com/ronalehm/next-js-template-v2/pull/33) · rama `audit/users-management` → `main` · commit probado exacto `c59a0efa410935f935e1eeaeb2e4fe51f4136ba0` · fecha 2026-11-12 · alcance: PR.
docs/evidence/users-logs-hardening-uat.md:5:El commit probado es de solo documentación sobre el commit de código `3ac960aace5676cbe35b700c95f06e78d8facd5d`. Evaluación de impacto: el código no cambió entre ambos; ajena → revisión técnica y 411 pruebas dirigidas vigentes.
docs/evidence/users-logs-hardening-uat.md:14:- PR: #33 · Rama: `audit/users-management` · Commit exacto: `c59a0efa410935f935e1eeaeb2e4fe51f4136ba0`
```

Juicio de los hallazgos:

| Archivos | Líneas | Qué es | ¿Suposición de formato en código? |
|---|---|---|---|
| `docs/evidence/*.md` (9 archivos) y `docs/RELEASE-v0.1.0-PROPUESTA.md` | 25 | Ids de commit de 40 caracteres citados como registro histórico de evidencias del repositorio anterior (`next-js-template-v2`, SHA-1) | No: es texto histórico, no lo lee ningún programa |
| `docs/ROADMAP-template-v0.md:165` | 1 | Nombre de archivo propuesto `-sha1-archivo` para el repo anterior (H-17) | No |

Ningún archivo de código (`app/`, `modules/`, `lib/`, `components/`, `scripts/`, `proxy.ts`, configuración) aparece en la búsqueda.

Estado: **PASS con salida** (hallazgos listados y juzgados, como admite la salida esperada de HF-04).

## I-01 · Referencias de 40 y 64 caracteres

Comandos (en `$W`, repos desechables):

```
$ git init --object-format=sha256 "$W/a" && git commit --allow-empty -m t && git rev-parse HEAD
f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4
[I-01] HEAD length in sha256 repo | expected: 64 | observed: 64 | MATCH
$ git init --object-format=sha1 "$W/b" && git commit --allow-empty -m t && git rev-parse HEAD
1eb2cd042b13aaee1760f43c360f38d43b58aa91
[I-01] HEAD length in sha1 repo | expected: 40 | observed: 40 | MATCH
$ git rev-parse --verify "0000000000000000000000000000000000000000^{commit}"   (in the sha256 repo)
fatal: Needed a single revision
exit=128
[I-01] 40-character reference in sha256 repo | expected: !=0 | observed: !=0 | MATCH
```

Estado: **PASS con salida**.

## I-02 · Hooks y agentes SDD/ODD

Comando: `git grep -nEi '[0-9a-f]{40}|sha-?1|hash-object|rev-parse --short|\.length *(===|==) *(40|64)' -- .claude AGENTS.md CLAUDE.md docs/SETUP.md`

```
.claude/hooks/spec-approval.test.mjs:1348:    "git rev-parse HEAD", "git rev-parse --short HEAD", "git rev-parse --abbrev-ref HEAD", "git rev-parse --show-toplevel",
exit=0 (1 = no results)
$ git ls-files .claude/agents .claude/settings.json   (files covered by the search)
.claude/agents/developer.md
.claude/agents/orchestrator.md
.claude/agents/product.md
.claude/agents/reviewer.md
.claude/agents/spec.md
.claude/settings.json
```

Juicio: `.claude/hooks/spec-approval.test.mjs:1348` es la lista de comandos permitidos al agente `product` que prueba el test; `git rev-parse --short HEAD` es un comando de la allowlist y no impone un largo. Suposición de longitud: **no**. Los cinco agentes y `.claude/settings.json` están dentro del alcance de la búsqueda y no tienen resultados.

Límite de la búsqueda: el patrón de I-02 no detecta un cuantificador como `{7,40}` dentro de una expresión regular. La suposición de longitud del validador `REV` se trata en I-03b; el PASS de I-02 no significa «sin suposiciones de longitud en el hook».

Estado: **PASS con salida**.

## I-03a · Validador REV: capa sintáctica

Comando por caso, en la copia desechable y sin ejecutar `record`:
`printf '%s' '{"agent_type":"product","tool_name":"Bash","tool_input":{"command":"git show --no-ext-diff --no-textconv <rev>"}}' | node.exe .claude/hooks/spec-approval.mjs relay; echo "exit=$?"`

| Caso | Revisión | Exit | Resultado | Esperado | Coincide |
|---|---|---|---|---|---|
| V64 | `f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4` | 0 | admitido | admitido | Sí |
| A7 | `f92a2ee` | 0 | admitido | admitido | Sí |
| A12 | `f92a2eed72f0` | 0 | admitido | admitido | Sí |
| I40 | `deadbeef` × 5 (40 hex, sin objeto) | 0 | admitido | se registra | Registrado |
| N64 | `deadbeef` × 8 (64 hex, sin objeto) | 0 | admitido | se registra | Registrado |
| X1 | `HEAD@{1}` | 2 | negado: «el comando no encaja en la gramática positiva de product (RN-C07)…» | negado | Sí |
| X2 | `HEAD..HEAD~1` | 2 | negado: «comando fuera de la allowlist C1 de product (RN-C02, RN-C05)…» | negado | Sí |
| X3 | `-p` | 2 | negado: «comando fuera de la allowlist C1 de product (RN-C02, RN-C05)…» | negado | Sí |

Tests del hook en la copia. La copia usa el `node_modules` del repo real a través de un enlace (junction) y Vitest corre con `--cache=false --fsModuleCache=false` para no escribir en él. Límite de RN-11: `node_modules` está ignorado por Git, así que `git status` no detectaría una escritura ahí; la garantía es la configuración de Vitest, no el `git status`.

```
$ npx vitest run .claude/hooks
 Test Files  1 passed (1)
      Tests  85 passed (85)
   Duration  93.64s (tests 100%)
exit=0
[I-03a] hook tests | expected: 0 | observed: 0 | MATCH
```

I40 y N64 son admitidos: la capa sintáctica no resuelve objetos, como declara la spec; la resolución la prueba I-03c.

Estado: **PASS con salida**.

## I-03b · Validador REV: suposición de formato en el patrón

```
$ grep -n 'const REV\|const rev\|REV.test' .claude/hooks/spec-approval.mjs
541:const REV = /^(?:HEAD|[0-9a-fA-F]{7,40}|[A-Za-z0-9_][A-Za-z0-9._/-]*)(?:[~^]\d{0,3})*$/;
548:const rev = (value) => {
549:  if (!REV.test(value) || value.includes("..")) return "deny";
552:const revArg = (t) => (t.quoted ? "deny" : rev(t.value));
$ grep -nE 'git (log|show|diff|blame)[^"]*[0-9a-fA-F]{7,}|REV' .claude/hooks/spec-approval.test.mjs
exit=1 (1 = no test names a hex id or REV)
pattern literal unchanged; alternative that admits each case:
[I-03b] V64 (length 64) -> generic ref name
[I-03b] A7 (length 7) -> hex {7,40}
[I-03b] A12 (length 12) -> hex {7,40}
[I-03b] I40 (length 40) -> hex {7,40}
[I-03b] N64 (length 64) -> generic ref name
```

El grep del script no encuentra tests que nombren un id hexadecimal (exit 1), pero sí hay tests que ejercen `REV` con revisiones simbólicas, leídos en `.claude/hooks/spec-approval.test.mjs`:

- Admitidas (líneas 1342-1349): `git log HEAD^`, `git log --oneline HEAD`, `git show --no-ext-diff --no-textconv HEAD~1`, `git diff --no-ext-diff --no-textconv HEAD~3..HEAD`, `git blame -L 1,5 HEAD -- README.md`, entre otras.
- Negadas (líneas 1394-1395): `git log HEAD@{1}`, `git diff --no-ext-diff --no-textconv HEAD...main`.

Ninguno usa un id hexadecimal, ni de 40 ni de 64 caracteres.

Hallazgo (conservado de la revisión del 2026-12-10 y confirmado con esta salida): la alternativa hexadecimal del patrón es `[0-9a-fA-F]{7,40}`, con 40 como largo máximo, que es el de SHA-1. Un id SHA-256 de 64 caracteres no entra por esa alternativa: se admite solo porque también encaja en la alternativa genérica de nombres de referencia. Como ningún test usa un id hexadecimal, un cambio en la alternativa genérica podría negar los ids de 64 sin que falle ningún test.

Estado: **FAIL**, según la regla de la spec («una suposición de longitud de 40 en el validador es FAIL con severidad propuesta»).

- Severidad propuesta: baja. Hoy no hay efecto funcional, porque V64, A7 y A12 son admitidos (I-03a). El riesgo es latente: depende de la alternativa genérica y no tiene test que lo fije.
- Bloquea la release: no (propuesta; la confirma el Tech Lead, RN-15).
- Corrección: spec aparte con `autorizo gobierno` (por ejemplo, `{7,64}` y un test con ids de 64). Esta spec no edita el hook.

## I-03c · Resolución efectiva por Git

```
$ git rev-parse --verify "f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4^{commit}"   (in a)
f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4
exit=0
$ git rev-parse --verify "f92a2ee^{commit}"   (in a)
f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4
exit=0
$ git rev-parse --verify "f92a2eed72f0^{commit}"   (in a)
f92a2eed72f0ac47c93395100860a925a938c69413df061d8abc5da0f59110c4
exit=0
$ git rev-parse --verify "deadbeefdeadbeefdeadbeefdeadbeefdeadbeef^{commit}"   (in a)
fatal: Needed a single revision
exit=128
$ git rev-parse --verify "deadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef^{commit}"   (in a)
fatal: Needed a single revision
exit=128
$ git rev-parse --verify "1eb2cd042b13aaee1760f43c360f38d43b58aa91^{commit}"   (in b)
1eb2cd042b13aaee1760f43c360f38d43b58aa91
exit=0
```

V64, A7 y A12 resuelven al mismo id de 64; I40 y N64 no resuelven; en el repo sha1, el id de 40 resuelve. Los seis casos dan `MATCH`.

Estado: **PASS con salida**.

## Repo real sin cambios

```
git status --porcelain before:
 M docs/specs/approvals.jsonl
 M docs/specs/template-v0-sha256-ready.md
?? docs/specs/template-v0-sha256-ready.md.sig
?? scripts/git-sha256/
git status --porcelain after:
 (idéntico)
[RN-05] real repo status unchanged | expected: yes | observed: yes | MATCH
CLEANUP: /tmp/tmp.DGbMoPLVjD removed
```

Los cambios previos son los de la aprobación de la spec (registro del hook, `Estado`, firma) y los scripts de la fase; el script no agregó ninguno.
