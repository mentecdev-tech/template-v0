# Evidencia E2-01 Fase 1 · T2: firmas SSH y ledger de aprobaciones

- Spec: `docs/specs/template-v0-sha256-ready.md` (Fase 1, aprobada y firmada el 2026-12-11).
- Ítems: I-04a, I-04b, I-04c, I-05.
- Script: `scripts/git-sha256/check-signatures.sh`.
- Ejecutó: `ronalehm` (persona), en Git Bash desde la raíz del repo, rama `security/e2-01-f1-sha256-ready` (RN-12). El agente escribió el script, comprobó su sintaxis con `bash -n` y leyó la salida desde el archivo que entregó la persona.
- Fecha de la ejecución válida: 2026-12-13T03:11:54Z.
- Entorno: `git version 2.49.0.windows.1`, `ssh-keygen` de Git for Windows (`/usr/bin/ssh-keygen`), `MINGW64_NT-10.0-26300 3.5.7 x86_64`, Node `v26.12.1`.
- Claves: solo claves ed25519 de prueba generadas en `mktemp -d` y eliminadas al terminar. No se usó la clave `spec_approval`, el `~/.claude/spec-allowed-signers` real, el modo `record` ni el ledger real para escribir.
- Enmascarado: las rutas de usuario se reemplazan por `<TEMP>`.

Ejecución anterior descartada: la corrida de 2026-12-13T03:04:51Z no pudo ejecutar los tests del hook por el mismo defecto del script descrito en `template-v0-sha256-refs-hooks.md` (enlace a `node_modules`). Se corrigió el script y se volvió a ejecutar completo. Esa corrida no se usa como evidencia de ningún ítem.

Las tres cosas se tratan por separado (RN-01): I-04a firma una declaración que contiene el hash SHA-256 de una spec; I-04b e I-04c firman objetos Git cuyo id es de 64 caracteres; la firma SSH es la misma técnica en los tres casos, pero lo firmado es distinto.

## I-04a · Firma SSH de una declaración de aprobación

Comandos (copia desechable del repo con una spec ficticia `docs/specs/sha256-fake.md`):

```
$ ssh-keygen -t ed25519 -N "" -f "$W/k" -C test
test key fingerprint: 256 SHA256:Yd5VnXNBP15AedGlBXNh576IG8b8fH7QnIYwB4823Rg test (ED25519)
$ node.exe .claude/hooks/spec-approval.mjs statement docs/specs/sha256-fake.md   (in the disposable copy)
exit=0
spec-approval
<TEMP>\tmp.e9QpICfVus\repo
docs/specs/sha256-fake.md
88194a5763cf4bff49a7e39282d02e5df88bdc65de9eb7b9e028b742d00741d9
Fase 1
$ ssh-keygen -Y sign -f "$W/k" -n spec-approval "$W/stmt"
Signing file /tmp/tmp.e9QpICfVus/stmt
Write signature to /tmp/tmp.e9QpICfVus/stmt.sig
$ ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt"
Good "spec-approval" signature for approver with ED25519 key SHA256:Yd5VnXNBP15AedGlBXNh576IG8b8fH7QnIYwB4823Rg
exit=0
[I-04a] intact statement verifies | expected: 0 | observed: 0 | MATCH
$ cmp "$W/stmt" "$W/stmt.bad"   (altered copy)
/tmp/tmp.e9QpICfVus/stmt /tmp/tmp.e9QpICfVus/stmt.bad differ: char 95, line 4
$ ssh-keygen -Y verify -f "$W/signers" -I approver -n spec-approval -s "$W/stmt.sig" < "$W/stmt.bad"
Signature verification failed: incorrect signature
Could not verify signature.
exit=255
[I-04a] altered statement fails | expected: !=0 | observed: !=0 | MATCH
```

La línea 4 de la declaración es el hash SHA-256 de la spec ficticia (64 hex); alterar un byte de esa línea invalida la firma.

Estado: **PASS con salida**.

## I-04b · Firma SSH de commits

Repo sha256 desechable con `gpg.format=ssh`, `user.signingkey` = clave de prueba y `gpg.ssh.allowedSignersFile` propio:

```
$ git commit -S --allow-empty -m s && git verify-commit HEAD
commit: f9695b8ab2d2eabad2f9ba942874f29f5e21a224533b36adcd28157114a103ea (length 64)
Good "git" signature for audit@example.invalid with ED25519 key SHA256:Yd5VnXNBP15AedGlBXNh576IG8b8fH7QnIYwB4823Rg
exit=0
[I-04b] signed commit verifies | expected: 0 | observed: 0 | MATCH
$ git -c gpg.ssh.allowedSignersFile="$W/gsigners-other" verify-commit HEAD   (signing key absent)
Good "git" signature with ED25519 key SHA256:Yd5VnXNBP15AedGlBXNh576IG8b8fH7QnIYwB4823Rg
No principal matched.
exit=1
[I-04b] verification without the key fails | expected: !=0 | observed: !=0 | MATCH
```

En el negativo, `ssh-keygen` informa que la firma es criptográficamente válida, pero ningún firmante autorizado coincide («No principal matched.») y `git verify-commit` termina con exit 1: la verificación falla, que es lo esperado.

Estado: **PASS con salida**.

## I-04c · Firma SSH de tags

```
$ git tag -s v-test -m t && git verify-tag v-test
Good "git" signature for audit@example.invalid with ED25519 key SHA256:Yd5VnXNBP15AedGlBXNh576IG8b8fH7QnIYwB4823Rg
exit=0
[I-04c] signed tag verifies | expected: 0 | observed: 0 | MATCH
$ git tag -a v-unsigned -m u && git verify-tag v-unsigned
error: no signature found
exit=1
[I-04c] unsigned tag fails verification | expected: !=0 | observed: !=0 | MATCH
```

Estado: **PASS con salida**.

## I-05 · Ledger de aprobaciones

Lectura del ledger real (solo lectura; imprime claves y largos, nunca valores):

```
$ node.exe -e "<parse each line; print keys and length of hex fields>" docs/specs/approvals.jsonl
line 1: keys=[spec,hash,approver,date,sig] hex=[hash:64,sig:64]
line 2: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 3: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 4: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 5: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 6: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 7: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 8: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 9: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 10: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 11: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 12: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 13: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 14: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 15: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 16: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 17: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 18: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 19: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 20: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 21: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 22: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 23: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 24: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 25: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 26: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 27: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 28: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 29: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 30: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 31: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 32: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 33: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 34: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 35: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 36: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 37: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 38: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 39: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
line 40: keys=[spec,hash,phase,approver,date,sig] hex=[hash:64,sig:64]
lines=40 invalid=0 hexFieldsOfLength40=0
exit=0
[I-05] every ledger line is valid JSON | expected: 0 | observed: 0 | MATCH
```

Los campos con forma de hash son `hash` (SHA-256 del contenido de la spec, 64 hex) y `sig` (HMAC-SHA-256 de la entrada, 64 hex). Ninguno es un id de objeto Git ni depende de 40 caracteres.

Tests del hook en la copia desechable (cubren el ledger; `record` no se ejecuta sobre el ledger real). La copia usa el `node_modules` del repo real a través de un enlace (junction), con `--cache=false --fsModuleCache=false`. Límite de RN-11: `node_modules` está ignorado por Git, así que `git status` no detectaría una escritura ahí.

```
$ npx vitest run .claude/hooks
 Test Files  1 passed (1)
      Tests  85 passed (85)
   Duration  99.30s (tests 100%)
exit=0
[I-05] hook tests (cover the ledger) | expected: 0 | observed: 0 | MATCH
```

Ledger, firmantes autorizados y repo real sin cambios (AC-10):

```
[RN-05] real repo status unchanged | expected: yes | observed: yes | MATCH
[AC-10] docs/specs/approvals.jsonl sha256 unchanged | expected: cc431254aace0a33529c3e4206b56ff5979f500ac4212a3e5c8c1085c0720fcb | observed: cc431254aace0a33529c3e4206b56ff5979f500ac4212a3e5c8c1085c0720fcb | MATCH
[AC-10] ~/.claude/spec-allowed-signers sha256 unchanged | expected: 0985e8f858087738b118866ea6bb361dddca3baf891b68bee851e4969208bfd6 | observed: 0985e8f858087738b118866ea6bb361dddca3baf891b68bee851e4969208bfd6 | MATCH
CLEANUP: /tmp/tmp.e9QpICfVus removed (test keys included)
```

Estado: **PASS con salida**.
