# Template V0 (MENTEC)

Plantilla base oficial de MENTEC (`mentecdev-tech/template-v0`) para proyectos independientes desarrollados con Next.js, Clerk y PostgreSQL, con un flujo de trabajo gobernado por **SDD (Spec Driven Development)** y **ODD-LIGHT**. Proviene de Template V2 PRO (`ronalehm/next-js-template-v2`), importado en un único commit con formato de objetos SHA-256. El repositorio de la plantilla no es una aplicación de producción: cada derivado mantiene identidad, repositorio, credenciales, base de datos y despliegue propios.

Este proyecto sigue el gobierno de MENTEC: <https://github.com/mentecdev-tech/mentec-governance>. El plan de trabajo vigente es [`docs/ROADMAP-template-v0.md`](docs/ROADMAP-template-v0.md).

## Estado del template

**Etapa:** 2, specs de seguridad en orden. E2-01 (`template-v0-sha256-ready`) tiene la Fase 1 aprobada e implementada (PR #20, 2026-12-13; informe en `docs/security/sha256-readiness.md`); su Fase 2 y las demás specs del roadmap siguen sin aprobar. **Clasificación:** plantilla base N2 que debe aplicar los controles de N3 y dejar resuelto el camino de R3, porque sus derivados los heredan (`GOVERNANCE.md` §3). **Dictamen inicial:** [AUD-001](https://github.com/mentecdev-tech/mentec-governance/issues/11), nivel L2.

| Área | AS-IS (estado verificado) | TO-BE (objetivo, en el roadmap) |
| --- | --- | --- |
| Repositorio | Privado, formato de objetos `sha256`. `main` sin ruleset ni protección de rama | Ruleset en `main` con PR, 1 aprobación humana, checks obligatorios y sin bypass (E2-02) |
| CI | GitHub Actions solo en `pull_request` a `main`: `checks` (lint, Vitest, build) y `audit` (`npm audit --omit=dev --audit-level=high`) | Disparo también en `main` y Actions fijadas por SHA (E2-02) |
| Secretos | Sin secretos en el repositorio. Gitleaks 8.30.1 probado con SHA-256 (E2-01 F1, I-16: detecta un secreto sintético y cita el commit de 64 caracteres), pero no integrado | Gitleaks en pre-commit (S13) y opcional en CI (E2-05) |
| Dependencias | Dependabot abre PR de versión; alertas y actualizaciones de seguridad desactivadas | Dependabot con alertas de seguridad (S14) y política de advisories críticas (E2-02, E2-05) |
| Autenticación | Clerk. Política decidida: alta solo por invitación con Clerk en modo Restricted; se configura en el panel de Clerk de cada derivado | Modo Restricted verificado por una persona y denegación por defecto en `/api/*` (E2-03) |
| Cabeceras | CSP en modo Report-Only (`proxy.ts`). HSTS solo en producción (`next.config.ts`) | CSP efectiva con política propia y HSTS verificado sobre HTTPS real (E2-06) |
| Rate limiting | No implementado | Definido e implementado según plataforma (E2-04) |
| Base de datos | Neon como base de demo (`@neondatabase/serverless`). Sin RLS ni separación de roles de base de datos | Mínimo privilegio y RLS sobre PostgreSQL genérico; R3/R4 con PostgreSQL propio en Proxmox (E2-07). Compatibilidad del driver con PostgreSQL estándar: NO VERIFICADO |
| Despliegue | Sin despliegue del template | Derivados N1–N2: Vercel. N3/N4: Docker + Dokploy sobre Proxmox (`standards/06`) |
| Logs y auditoría | Algunos registros de error incluyen el mensaje original | Logs sin datos sensibles y registro de auditoría (E2-05) |
| Agentes | `AGENTS.md` con reglas de agentes e identidad de Engram `template-v0` (E0-04, PR #17) | Mantener alineado con el gobierno MENTEC |

Los controles de la columna TO-BE **no están implementados** hasta que su spec se apruebe, se implemente y se verifique con evidencia (comando, fecha y salida).

## Arquitectura de reutilización

```text
Template V0 (código base y gobierno de desarrollo)
  ├── Derivado N1–N2 → Git, Clerk, PostgreSQL y Vercel propios
  └── Derivado N3–N4 → Git, Clerk, PostgreSQL propio y Docker + Dokploy sobre Proxmox
```

**No reutilizar secretos, conexiones, usuarios administrativos ni firmas locales del origen.** Las aprobaciones y autorizaciones de SDD son específicas de la raíz del proyecto, la fase y la firma del aprobador; no se heredan como permisos válidos de un derivado.

## Tecnologías

| Área | Tecnología |
| --- | --- |
| Framework | Next.js 16 (App Router), React 19, TypeScript strict |
| Interfaz | Tailwind CSS v4, shadcn/ui (`base-nova`, Base UI), lucide-react |
| Datos y estado | axios, TanStack Query, TanStack Table, zod, zustand |
| Autenticación | Clerk |
| Persistencia | Neon PostgreSQL |
| Pruebas | Vitest, Testing Library y CI de GitHub Actions |

**Requisitos:** Node.js 26.x y npm; `.nvmrc`, `.node-version` y `engines.node` declaran la rama 26. En Windows, utiliza un gestor de versiones compatible con Windows; `nvm` de Linux/macOS no tiene por qué usar los mismos comandos.

## Cómo crear un proyecto independiente

**Objetivo:** obtener un repositorio propio, con identidad, gobierno SDD, instancia Clerk, base Neon y posterior despliegue independientes. No basta con ejecutar `git clone` sobre el repositorio de origen: ese comando deja `origin` apuntando a Template V0 y conserva su historial.

### Paso 1. Crear el repositorio del proyecto

**Ruta reportada como validada en Template V2 PRO (NO VERIFICADO en template-v0):** utilizar el agente de replicación aislada ya probado o el procedimiento manual **Bootstrap B1 v1.2**. Sus nombres, comandos y evidencia deben enlazarse desde una ubicación estable antes de declararlos incluidos en una Release; este README no inventa una invocación del agente ni sustituye el manual.

**Ruta nativa de GitHub (alternativa):** este repositorio tiene habilitado **Use this template**. Como es privado, solo lo pueden usar las cuentas con acceso.

1. Abrir [Template V0](https://github.com/mentecdev-tech/template-v0) en GitHub y elegir **Use this template → Create a new repository**.
2. Seleccionar propietario, nombre y visibilidad del **nuevo** proyecto (por ejemplo, `proyecto-mbc`; mantenerlo privado si corresponde).
3. Crear el repositorio y clonarlo desde **su nueva URL**, no desde la URL del Template. En PowerShell, desde la carpeta donde guardarás los proyectos:

   ```powershell
   git clone https://github.com/USUARIO/PROYECTO-NUEVO.git
   cd PROYECTO-NUEVO
   git remote -v
   git branch --show-current
   ```

   Sustituir `USUARIO/PROYECTO-NUEVO` por el destino real. `origin` debe apuntar **solo al repositorio nuevo**; revisar la identidad del proyecto en `package.json`, `package-lock.json` y el README antes de empezar a desarrollar.

4. **Separar el gobierno histórico del origen antes del primer uso.** `Use this template` crea historial Git propio, **pero copia también archivos del árbol**, incluidas specs, firmas y registros históricos del Template. **No** tratarlos como aprobaciones del proyecto nuevo. Aplicar la cuarentena y configuración de firma propia descritas en Bootstrap B1 v1.2; preservar la evidencia histórica fuera del flujo activo del derivado. La ruta nativa no equivale por sí sola a una instalación B1/B2 validada.

### Paso 2. Crear Clerk exclusivo del proyecto

1. Entrar en [Clerk Dashboard](https://dashboard.clerk.com/) y crear una **aplicación/instancia de Development** para el proyecto nuevo.
2. En **API Keys**, identificar `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` y `CLERK_SECRET_KEY` **de esa misma instancia**.
3. Si el proyecto usa el webhook implementado en el Template, configurar el endpoint correspondiente en Clerk y obtener `CLERK_WEBHOOK_SIGNING_SECRET` para **ese** endpoint.
4. Conservar las claves privadas fuera de Git. No reutilizar una instancia de Clerk del Template, AppMADRE, CRM-IA ni producción.

### Paso 3. Crear Neon exclusivo del proyecto

1. Entrar en [Neon Console](https://console.neon.tech/) y crear preferiblemente **un proyecto Neon nuevo** para el derivado, con la región y la base de datos deseadas.
2. Identificar y registrar **sin contraseñas** el proyecto, rama, base de datos y hosts previstos para aplicación y migraciones. Una rama llamada `production` dentro de un proyecto Neon aislado **no implica** que se esté usando la base PROD del Template: verificar el ID del proyecto completo.
3. Copiar la conexión **pooled** (host `-pooler`) a `DATABASE_URL` para la aplicación; copiar la conexión **directa** a `DATABASE_URL_UNPOOLED` para las migraciones y el alta administrativa. Ambas deben señalar el mismo proyecto/rama/base de prueba.
4. No reutilizar conexiones, credenciales ni datos de otros proyectos.

### Paso 4. Configurar la copia y comprobar el aislamiento

1. Instalar Node.js 26.x y, dentro del nuevo proyecto, ejecutar `npm ci --ignore-scripts`.
2. Copiar `.env.example` a `.env.local` y colocar las claves **del proyecto nuevo**, nunca en el README ni en un commit.
3. Verificar que `.env.local` está ignorado y no rastreado por Git; confirmar en la **misma sesión de terminal** las variables efectivas, incluidas variables heredadas que puedan prevalecer.
4. Cotejar los destinos reales de Clerk, `DATABASE_URL` y `DATABASE_URL_UNPOOLED` con sus paneles **antes de conectar, migrar o conceder roles**. Los scripts actuales usan `DATABASE_URL_UNPOOLED || DATABASE_URL`: si falta la primera, recurren a la segunda. No ejecutar en caso de duda.

La guía con instrucciones y comprobaciones es [`docs/INSTALACION.md`](docs/INSTALACION.md); las autorizaciones están en [`docs/SETUP.md`](docs/SETUP.md).

### Paso 5. Instalar y validar funcionalmente (solo en el entorno aislado)

Una vez confirmados los destinos y obtenidas las autorizaciones aplicables:

```bash
npm run db:migrate
npm run db:grant-superadmin -- CORREO-DE-PRUEBA
npm run dev
```

Reemplazar `CORREO-DE-PRUEBA` por un correo realmente controlado en la instancia Clerk del derivado. Comprobar en `localhost` el inicio de sesión, que las migraciones se aplicaron **solo** a Neon de prueba y que el superadministrador tiene acceso administrativo mientras que un usuario normal no lo tiene. No copiar cuentas, secretos ni aprobaciones del origen.

### Paso 6. Trabajar y desplegar con identidad propia

Crear ramas y PR **en el repositorio nuevo**, ejecutar Reviewer y CI, obtener las aprobaciones del proyecto y configurar el despliegue por entorno según su clasificación: Vercel para N1–N2; Docker + Dokploy sobre Proxmox para N3–N4 (`standards/06` del gobierno). El despliegue es una etapa distinta de la instalación local. Para más detalles y requisitos de seguridad consulta [`docs/INSTALACION.md`](docs/INSTALACION.md) y el gobierno vigente de `main` del repositorio receptor.

**Pendiente de documentación de entrega:** incorporar el enlace verificable al manual B1 v1.2, el identificador/invocación del agente replicador y las evidencias de B2 y despliegue. Esos artefactos fueron reportados como probados en Template V2 PRO, pero este README no los presenta como archivos versionados cuando no lo están.

## Arranque de una copia ya independizada

```bash
npm ci --ignore-scripts
# Configurar .env.local a partir de .env.example y cotejar los destinos efectivos
# Los siguientes comandos se ejecutan únicamente sobre recursos aislados y autorizados:
# npm run db:migrate
# npm run db:grant-superadmin -- admin-de-prueba@ejemplo.com
npm run dev  # http://localhost:3000
```

La instalación con `--ignore-scripts` está documentada para las dependencias de esta plantilla; los derivados que añadan paquetes pueden requerir otro procedimiento. El build necesita las `devDependencies`. Para la preparación completa consulta [`docs/INSTALACION.md`](docs/INSTALACION.md), no ejecutes migraciones basándote únicamente en este bloque.

## Comandos disponibles

| Comando | Función |
| --- | --- |
| `npm run dev` | Servidor local |
| `npm run build` | Compilación y comprobación de tipos |
| `npm run start` | Ejecutar el build |
| `npm run lint` | ESLint |
| `npx vitest run` | Pruebas una vez |
| `npm test` | Vitest en modo watch |
| `npx shadcn@latest add <componente>` | Añade un componente de shadcn/ui a `components/ui/` |
| `npm run db:migrate` | Aplica migraciones pendientes al destino configurado; requiere verificación y autorización |
| `npm run db:grant-superadmin -- <correo>` | Concede rol inicial en el destino configurado; requiere verificación y autorización |

## Estructura

```text
app/                    Rutas Next.js
components/ui/          Componentes base
components/shared/      Componentes reutilizables
hooks/                  Hooks compartidos
lib/                    Utilidades y acceso global
modules/<dominio>/       Código de dominio
db/migrations/          Migraciones SQL
scripts/                 Scripts de operación
docs/SETUP.md            Fuente normativa de desarrollo y gobierno
docs/INSTALACION.md      Guía funcional complementaria
docs/specs/             Especificaciones SDD y evidencia histórica
.claude/agents/          Agentes del flujo de trabajo
.claude/hooks/           Controles técnicos de aprobación
.github/workflows/       CI de PR
```

## SDD/ODD y cinco agentes

La fuente normativa del flujo de desarrollo y sus aprobaciones es [`docs/SETUP.md`](docs/SETUP.md). El Template incorpora **cinco agentes**, con responsabilidades diferentes:

| Agente | Cuándo se utiliza | Qué hace |
| --- | --- | --- |
| `orchestrator` | Al recibir la solicitud y para coordinar el cierre | Clasifica READ-ONLY, BUILD, SDD-LITE o SDD-ADVANCED; organiza implementación, revisión y validación |
| `spec` | Cuando la ruta elegida es SDD | Redacta una especificación en borrador; no la aprueba |
| `developer` | Con tarea BUILD válida o fase SDD aprobada | Implementa los cambios autorizados y realiza pruebas focalizadas |
| `reviewer` | Después de la implementación | Revisa requisitos, cambios y pruebas; su APROBADO técnico **no es** aceptación funcional |
| `product` | **Cuando una funcionalidad necesita UAT, después del gate técnico y de la preparación del entorno** | Guía una prueba funcional a la vez, analiza las evidencias aportadas por Producto y entrega el paquete de resultados al Orchestrator |

Iniciar trabajo de desarrollo:

```bash
claude --agent orchestrator
```

En la ruta SDD, el usuario humano debe escribir `apruebo docs/specs/<slug>.md` y firmar desde **su propia terminal** la declaración generada por el hook con una clave SSH admitida. El comando en el chat y el registro HMAC no bastan; el `gate` debe aceptar la aprobación firmada. Los archivos de gobierno requieren adicionalmente `autorizo gobierno docs/specs/<slug>.md` y una firma de gobierno para esa sesión. **No copiar las aprobaciones o firmas históricas del origen al derivado.** Consultar [`docs/SETUP.md` §3](docs/SETUP.md) para el procedimiento exacto.

### ¿Cuándo usar el agente `product`?

**Úsalo para validar el resultado funcional de un desarrollo**, antes de la aceptación funcional de Producto y del gate de liberación que corresponda. Algunos ejemplos son registrar/editar usuarios, comprobar permisos de la aplicación o validar una pantalla o flujo modificado. No se utiliza para crear el repositorio, instalar Clerk/Neon, migrar datos, implementar funcionalidades ni sustituir a `reviewer`. Una tarea exclusivamente documental puede recibir la decisión justificada «UAT no aplicable», según `docs/SETUP.md`; esto no elimina la revisión técnica o CI.

El flujo real es:

1. **Desarrollar y revisar.** `orchestrator` coordina la tarea; `developer` implementa y `reviewer` emite el dictamen técnico.
2. **Preparar la UAT.** Si corresponde validación funcional, `orchestrator` coordina con el Developer un entorno UAT aislado (**EUA**) con datos sintéticos o anonimizados y prepara un **brief** que incluya iniciativa, responsables, casos de prueba, PR/commit o versión exacta, URL, identificación y evidencia de aislamiento Clerk/Neon, y gate de inicio. **Una rama Git por sí sola no identifica la versión probada.** Sin evidencias suficientes de aislamiento, la ronda no comienza.
3. **Abrir otra sesión de Claude Code** desde el proyecto y ejecutar:

   ```bash
   claude --agent product
   ```

   `product` es un **agente principal independiente**: `orchestrator` no lo invoca como subagente. Si no se ha cargado un brief, ofrece tres opciones: **1. Iniciar una nueva validación** (solicita preparación a Orchestrator), **2. Utilizar una validación preparada por Orchestrator** (pegar el brief) o **3. Continuar una validación anterior** (pegar el checkpoint).
4. **Ejecutar la UAT asistida (E1).** `product` presenta **una prueba por interacción** con acción, resultado esperado y cómo informar el resultado. La persona de Producto ejecuta los pasos autorizados en el EUA y pega la evidencia. `product` la evalúa, sin inventar PASS ni continuar cuando falta evidencia. **Modo DIRECTA (E2) aún no habilitado.**
5. **Registrar y cerrar el circuito.** Producto entrega el paquete al `orchestrator`; un `developer` autorizado registra los resultados y observaciones en `docs/evidence/<slug>-uat.md`. Orchestrator clasifica y gestiona correcciones o backlog sin abrir un segundo flujo SDD. **Producto acepta o rechaza funcionalmente**; `reviewer` no sustituye esa decisión. La liberación a DEV Beta corresponde a DevOps/Integrador tras su gate, no al agente `product`.

**Referencias únicas de comportamiento:** [`docs/uat/product-agent.md`](docs/uat/product-agent.md) (E1, cards, comandos y paquete), [`docs/SETUP.md` — UAT y cambios solicitados](docs/SETUP.md) (reglas y gates) y [`docs/forms/uat.md`](docs/forms/uat.md) (registro). El agente `product` no escribe código, no inicia servidores, no ejecuta migraciones ni publica en GitHub o Linear.

## Control de cambios y entrega

El flujo recomendado es: **rama de trabajo → PR → Reviewer → CI (`checks` + `audit`) → decisión humana de merge → sincronización de `main` local**. La plantilla de PR está en [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md).

> **Estado verificado (2026-12-10, `gh api`):** `main` de template-v0 **no tiene ruleset ni protección de rama**. El ruleset `main-protection` que describía versiones anteriores de este README pertenecía al repositorio de origen (Template V2 PRO). La protección está en el roadmap (E2-02). Desde el 2026-12-10 los PR de template-v0 los revisa `oztacen`, reviewer humano independiente; la excepción [EXC-005](https://github.com/mentecdev-tech/mentec-governance/issues/13) quedó cerrada. Con el repositorio privado en plan gratuito, GitHub no permite rulesets, así que la aprobación previa al merge se cumple por procedimiento y no se fuerza técnicamente. Cada repositorio derivado configura su propia protección.

Git y `gh` que modifican estado los ejecuta una persona; los agentes preparan esos comandos y solo ejecutan comandos de lectura (`standards/01` del gobierno).

La propuesta de primera entrega y sus límites se documentan en [`docs/RELEASE-v0.1.0-PROPUESTA.md`](docs/RELEASE-v0.1.0-PROPUESTA.md). No publicar una GitHub Release ni afirmar «apto para producción» sin verificar su evidencia y obtener la autorización del Tech Lead.

## Skills recomendadas (opcionales)

Plugins y skills de Claude Code que complementan esta plantilla. Los comandos con `/plugin` se escriben dentro de Claude Code; reinicia la sesión después de instalar.

| Skill | Para qué | Instalación |
|---|---|---|
| [**frontend-design**](https://github.com/anthropics/claude-plugins-official) (Anthropic) | Interfaces con diseño cuidado en vez del aspecto genérico de IA. | `/plugin install frontend-design@claude-plugins-official` |
| [**ui-ux-pro-max**](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Base de estilos, paletas, tipografías y guías UX. | `/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill` y `/plugin install ui-ux-pro-max@ui-ux-pro-max-skill` |
| [**vercel-labs/agent-skills**](https://github.com/vercel-labs/agent-skills) | Buenas prácticas de React/Next.js. | `npx skills add vercel-labs/agent-skills` |
| [**ponytail**](https://github.com/dietrichgebert/ponytail) | Simplicidad KISS/YAGNI. | `/plugin marketplace add dietrichgebert/ponytail` y `/plugin install ponytail@ponytail` |
| [**caveman**](https://github.com/JuliusBrussee/caveman) | Respuestas compactas de Claude. | `/plugin marketplace add JuliusBrussee/caveman` y `/plugin install caveman@caveman` |
| [**superpowers**](https://github.com/obra/superpowers-marketplace) | Planificación, TDD y depuración. | `/plugin marketplace add obra/superpowers-marketplace` y `/plugin install superpowers@superpowers-marketplace` |

Las skills de diseño trabajan sobre shadcn/ui y los tokens existentes. `superpowers` y otras skills **no reemplazan** el proceso SDD, los hooks, Reviewer ni CI.
