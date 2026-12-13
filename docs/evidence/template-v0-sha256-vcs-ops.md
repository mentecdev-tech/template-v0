# Evidencia E2-01 Fase 1 · T3: operaciones Git, respaldo, integridad y gitleaks

- Spec: `docs/specs/template-v0-sha256-ready.md` (Fase 1, aprobada y firmada el 2026-12-11).
- Ítems: I-11, I-12, I-16 y reconfirmación de HF-05.
- Script: `scripts/git-sha256/git-ops.sh`.
- Ejecutó: `ronalehm` (persona), en Git Bash desde la raíz del repo, rama `security/e2-01-f1-sha256-ready` (RN-12). El agente escribió el script, comprobó su sintaxis con `bash -n` y leyó la salida desde el archivo que entregó la persona.
- Fecha de la ejecución válida: 2026-12-13T03:04:30Z.
- Entorno: `git version 2.49.0.windows.1`, `MINGW64_NT-10.0-26300 3.5.7 x86_64`, gitleaks `8.30.1`.
- Todos los repos son locales y desechables, en `mktemp -d`; no se contactó ningún remoto. Configuración de Git aislada (`GIT_CONFIG_GLOBAL` temporal, `GIT_CONFIG_NOSYSTEM=1`).
- Enmascarado: las rutas de usuario se reemplazan por `<TEMP>`; se quitaron los códigos de color ANSI de la salida de gitleaks.

Una corrida previa del mismo script (2026-12-12, entregada pegada en el chat) dio los mismos resultados en HF-05 e I-16, pero llegó incompleta (sin I-11 ni I-12); no se usa como evidencia.

## I-11 · clone, pull, push, merge, worktrees y tags

```
$ git init -q --bare --object-format=sha256 /tmp/tmp.eK0jvWRMS6/r.git
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/a push -q -u origin main
exit=0
$ git clone -q /tmp/tmp.eK0jvWRMS6/r.git /tmp/tmp.eK0jvWRMS6/c
exit=0
$ git -C "$W/c" rev-parse --show-object-format
sha256
$ git -C /tmp/tmp.eK0jvWRMS6/c merge -q --no-ff feat -m merge feat
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/c push -q origin main
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/a pull -q
exit=0
HEAD after pull: e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e (length 64)
$ git -C /tmp/tmp.eK0jvWRMS6/a worktree add -q /tmp/tmp.eK0jvWRMS6/wt -b w
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/a worktree list
<TEMP>/tmp.eK0jvWRMS6/a   e584882 [main]
<TEMP>/tmp.eK0jvWRMS6/wt  e584882 [w]
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/a tag -a v1 -m t
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/a push -q --tags
exit=0
$ git ls-remote "$W/r.git"
e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e	HEAD
e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e	refs/heads/main
7e93c6fae112b480199b1bbceebd0fca02a936a773436b219ddd9f2e3607472f	refs/tags/v1
e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e	refs/tags/v1^{}
exit=0
[I-11] ls-remote id lengths | expected: 64 | observed: 64 | MATCH
$ git init --bare --object-format=sha1 "$W/r1.git" && git push "$W/r1.git" main
fatal: the receiving end does not support this repository's hash algorithm
fatal: the remote end hung up unexpectedly
exit=128
[I-11] push to sha1 bare rejected | expected: !=0 | observed: !=0 | MATCH
```

Las 14 comprobaciones de I-11 dan `MATCH`: cada operación con exit 0, clone en `sha256`, `ls-remote` con ids de 64 y el push a un bare SHA-1 rechazado.

Estado: **PASS con salida**.

## I-12 · Respaldo con `git clone --mirror`, restauración e integridad

```
$ git clone -q --mirror --no-hardlinks /tmp/tmp.eK0jvWRMS6/a /tmp/tmp.eK0jvWRMS6/m.git
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/m.git fsck --full --strict
exit=0
$ git clone -q /tmp/tmp.eK0jvWRMS6/m.git /tmp/tmp.eK0jvWRMS6/rest
exit=0
$ git -C /tmp/tmp.eK0jvWRMS6/rest fsck --full --strict
exit=0
format: mirror sha256, restore sha256
HEAD original: e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
HEAD mirror:   e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
HEAD restore:  e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
$ git for-each-ref --format='%(refname) %(objectname)'   (original and mirror)
refs/heads/main e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
refs/heads/w e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
refs/remotes/origin/HEAD e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
refs/remotes/origin/main e5848823ff5d5f1ad2ef9004f4fea0feee8a95cc45dc8e3ce40d37974d67a70e
refs/tags/v1 7e93c6fae112b480199b1bbceebd0fca02a936a773436b219ddd9f2e3607472f
[I-12] references mirror = original | expected: yes | observed: yes | MATCH
corrupted object: m2.git/objects/53/b648aed24ade8f0e414c5b6bc875910e6902a06790064f13de729dac8654a5
byte 10: 83 -> 84
$ git -C "$W/m2.git" fsck --full --strict
error: inflate: data stream error (invalid code lengths set)
error: unable to unpack header of ./objects/53/b648aed24ade8f0e414c5b6bc875910e6902a06790064f13de729dac8654a5
error: 53b648aed24ade8f0e414c5b6bc875910e6902a06790064f13de729dac8654a5: object corrupt or missing: ./objects/53/b648aed24ade8f0e414c5b6bc875910e6902a06790064f13de729dac8654a5
missing commit 53b648aed24ade8f0e414c5b6bc875910e6902a06790064f13de729dac8654a5
exit=3
[I-12] corrupted object detected by fsck | expected: !=0 | observed: !=0 | MATCH
```

El respaldo es un clon espejo (`git clone --mirror`), no `git bundle` ni copia de directorio. El negativo se hizo sobre una segunda réplica espejo (`m2.git`), no sobre el original ni sobre el respaldo verificado.

Estado: **PASS con salida**.

## HF-05 · gitleaks 8.30.1 (reconfirmación)

```
$ gitleaks version
8.30.1
[HF-05] gitleaks version | expected: 8.30.1 | observed: 8.30.1 | MATCH
```

Estado de la reconfirmación: **PASS con salida**. Evidencia previa: E0-01 del roadmap (2026-12-10). HF-05 es antecedente y no cierra I-16.

## I-16 · gitleaks con SHA-256

```
$ gitleaks git --no-banner --redact -v "$W/g"   (clean repo)
INF 1 commits scanned.
INF scanned ~11 bytes (11 bytes) in 128ms
INF no leaks found
exit=0
$ gitleaks dir --no-banner --redact "$W/g"   (clean tree)
INF scanned ~11 bytes (11 bytes) in 2.02ms
INF no leaks found
exit=0
commit with the synthetic secret: b9a850cadfeac15f4d047175e881308eca6617cdd600012fa83e4ed57889eb75 (length 64)
$ gitleaks git --no-banner --redact -v "$W/g"   (with the synthetic secret)
Finding:     token = "REDACTED
Secret:      REDACTED
RuleID:      github-pat
Entropy:     4.634184
File:        config.txt
Line:        1
Commit:      b9a850cadfeac15f4d047175e881308eca6617cdd600012fa83e4ed57889eb75
Author:      SHA256 Audit
Email:       audit@example.invalid
Date:        2026-12-13T03:04:38Z
Fingerprint: b9a850cadfeac15f4d047175e881308eca6617cdd600012fa83e4ed57889eb75:config.txt:github-pat:1
INF 2 commits scanned.
INF scanned ~62 bytes (62 bytes) in 140ms
WRN leaks found: 1
exit=1
[I-16] finding cites the 64-character commit | expected: b9a850cadfeac15f4d047175e881308eca6617cdd600012fa83e4ed57889eb75 | observed: b9a850cadfeac15f4d047175e881308eca6617cdd600012fa83e4ed57889eb75 | MATCH
[I-16] secret redacted in the output | expected: no | observed: no | MATCH
$ gitleaks dir --no-banner --redact "$W/g"   (tree with the synthetic secret)
INF scanned ~62 bytes (62 bytes) in 11.6ms
WRN leaks found: 1
exit=1
```

El secreto sintético es aleatorio, con forma de token clásico de GitHub (`ghp_` + 36 caracteres), no pertenece a ninguna cuenta, no se imprime y se eliminó con el directorio (RN-10). El script comprueba que el valor no aparece en la salida.

Estado: **PASS con salida**.

## Repo real sin cambios

```
[RN-05] real repo status unchanged | expected: yes | observed: yes | MATCH
CLEANUP: /tmp/tmp.eK0jvWRMS6 removed (synthetic secret included)
```
