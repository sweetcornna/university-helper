# Changelog

All notable changes to this project will be documented in this file. The
format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.7.2] - 2026-12-29

### Fixed
- Debian and Ubuntu can now install the Linux package under the identifier
  `xuedao`. The desktop launcher still displays 学道, and existing resource
  paths and the updater signing key stay the same.

## [1.7.1] - 2026-12-29

### Fixed
- Linux AppImages now link to the icon inside the package, so desktop
  integrations can find it after installation.
- Linux downloads are named `xuedao_1.7.1_amd64.AppImage` and
  `xuedao_1.7.1_amd64.deb`. The updater uses the same names for the packages
  and their signatures.

### Changed
- Source builds use Node.js 26 and Vite 8. The production server image uses
  Python 3.13. Desktop and server dependencies have been refreshed.

## [1.7.0] - 2026-11-18

### Fixed
- Sign-in history shows processed, successful, and failed counts separately.
  It distinguishes an unconfirmed sign-in from a result that was not saved.
- A rejected background task start no longer clears the existing task and its
  logs. The countdown no longer announces every tick to screen readers.
- Read-only sign-in activities point to the 学习通 confirmation page instead of
  offering a submission action.
- 学习通刷课: since 1.6.0 every chapter failed with 「Chapter processing
  crashed」 and was retried five times before being skipped. The chapter page
  declares `mArg = ""` before it assigns the task list, and the new parser read
  the empty value. Only the object assignment is read now.
- 智慧树: since 1.6.0 loading a course's videos (and starting a task) always
  failed. The new login callback leaves a session cookie for another 知到
  host, which was sent to the video service and made it refuse every request.
  That cookie now stays on its own host, and signed requests use whole-second
  timestamps again.
- Errors logged with a traceback now include it in the container log; before,
  only the message line was written.
- 学习通刷课: without a 言溪 token the default 题库 chain no longer logs an
  initialisation error on every task; the token-less provider is left out.

### Changed
- Redesigned the web and desktop interfaces with simpler navigation and copy,
  responsive task views, and consistent light and dark themes.
- The 学习通 course workspace shows start blockers and chapter failures with
  suggested next steps.
- A failed chapter is no longer retried silently. The task log says why it
  failed on the first attempt and again when it is skipped, with a suggested
  next step, and `GET /course/status/{task_id}` returns the skipped chapters
  as `failures` (course, chapter, reason, hint).

## [1.6.0] - 2026-10-18

### Changed
- Each service is now its own workspace with tabs instead of one long page:
  学习通 › 课程学习 (选择课程 / 学习配置 / 执行与日志 / 任务记录 / 账号),
  学习通 › 课堂签到 (手动签到 / 待处理签到 / 自动监控 / 签到记录 / 账号) and
  智慧树 › 课程学习 (课程 / 学习配置 / 任务 / 账号). Every tab has its own link
  (`?tab=`); old links such as `?tab=login`, `?tab=status`, `?tab=settings`
  and `?tab=config` still open the right place.
- Pages are quieter: before you log in to a platform you only see a small
  login card, each panel has one main button, and an account chip in the
  page header shows who is logged in. The sidebar groups pages by platform.
- 课堂签到 no longer checks for sign-ins as soon as the page opens. It waits
  until the 学习通 account is verified, so a fresh visit no longer shows a red
  「登录已失效」 message.

### Added
- 课堂签到 can sign in to normal and location sign-ins that a teacher posts in
  a 学习通 group chat (「群聊」). It reads the newest message of your 50 most
  recent chats, or takes a pasted activity link / group and activity ID. A
  location sign-in is never submitted without a position: the page asks you to
  pick one on the map or use your current location, then submits it. Photo, QR,
  gesture and code sign-ins in group chats are shown but must be done in the
  学习通 App.
- 智慧树: with 自动答题 on, pop-up questions in videos are now answered and
  submitted while the video plays. A rejected answer marks the task as
  failed instead of counting the video as done.

### Fixed
- 签到检测: a failed check was shown as 「没有进行中的签到」. Expired 学习通
  logins, rate-limit pages, login redirects and platform errors are now
  reported as such, and the site login is not cleared when only the 学习通
  login expired.
- 签到检测 missed sign-ins that had been open for more than two hours, and
  could miss courses whose card used different field names. Sign-ins now run
  学习通's own pre-sign steps before submitting.
- 学习通课程内容 (活动/章节/资料/作业/考试):
  - every course showed 15 fake 「考试」 rows taken from page buttons;
  - 作业 failed with 「无权限的操作」 on every course. When a teacher hides a
    栏目 from students the page now says so, and a hidden link is retried with
    the URL from the course's own navigation;
  - empty 资料 lists and chapters without 任务点 showed an error instead of
    「暂无文件」 / the chapter titles;
  - a failed 栏目 keeps the error on screen with an 「在学习通打开」 link
    instead of clearing the panel.
- 智慧树: looking at an older task could show the newest task's progress, and
  sessions with a running task were cleaned up after an hour.
- 智慧树 login: QR and password logins follow the current 知到 login service,
  and Chinese text is padded correctly for encryption.
- 学习通刷课: chapters with several task cards submitted later cards with the
  first card's tokens.
- `scripts/hotfix_publish.sh` rejected valid paths on macOS because of how the
  system Bash matched control characters.

## [1.5.0] - 2026-09-27

### Added
- 学习通刷课 can now study part of a course. Open a course's 「选章节」 list and
  pick the last section to study; the task stops after that section and skips
  the rest. Each selected course can have its own end point, and courses with
  no choice are studied in full. The list is reloaded every time it is
  opened, so 已完成 and 待解锁 are current. If a reload no longer contains the
  chosen section, the choice goes back to 「全部章节」 and a message says so.
  If the section has gone by the time the task runs, that course is skipped
  and logged instead of being studied in full.
- 智慧树 (知到) can do the same per course. Press 「加载章节」 on the 课程 tab,
  choose a chapter under 「学到哪一章」, and the task stops after that
  chapter's last video. If a reload no longer contains the chosen chapter, the
  choice goes back to 「全部章节」 and a message says so. If the chapter is gone
  when the task starts, the start is refused with a message asking you to
  reload the list. The 课程结构 panel
  now lists the real chapters instead of one 「视频任务」 group.

### Fixed
- 智慧树: the video list no longer repeats the last task's videos once that
  task has ended. It is fetched fresh, so later chapters show up again after a
  partial task, and videos 知到 already counts as watched are marked completed.
- 智慧树: the 学习倍速 box showed 0.5x after the saved speed loaded as 1x or 2x,
  while tasks still ran at the saved speed. It now shows the real value.

## [1.4.7] - 2026-09-16

### Fixed
- Registration no longer fails with a bare "Internal server error" on some
  machines. The known causes are fixed or now return a message that says what
  to do:
  - on Windows clones, Git converted the database init script to CRLF line
    endings, so Postgres never created `tenant_template`;
  - the username `template` could delete the shared template database and
    break registration for everyone. Reserved names such as `template`,
    `postgres` and `root` are now rejected, and the template database is
    protected;
  - a busy template database is retried before giving up;
  - a missing template, a database account without `CREATEDB`, an unreachable
    database or a missing `users` table now return a 503 with guidance in
    Chinese;
  - database connections that the server had already closed are replaced
    instead of being reused.
- In the desktop app the login and register pages could be opened, and
  registering failed with a 500 because the desktop build has no accounts. The
  desktop app now skips those pages and opens the workbench directly.
- Desktop auto-update works for the first time. Earlier releases published no
  signed update files. Installed 1.4.0 to 1.4.6 apps download this release on
  their next start and restart without asking; from 1.4.7 on the app asks
  first.
- Closing or updating the desktop app now stops the whole local backend
  process. On macOS and Linux, `uh-backend` processes left behind by earlier
  versions are stopped on the next start. The Windows installer stops a
  running backend before replacing files.
- Server and network errors in the web app now read as plain Chinese
  messages instead of raw error text.
- Re-running the one-click installer keeps existing secrets and settings,
  applies only the options you pass, and no longer resets a `--host` install
  to `127.0.0.1`. It refuses to create a new database password when the
  database volume already exists.
- Updating with `--tag <version>` in a directory the installer downloaded now
  also brings its compose file and scripts to that version, not only the
  images.
- Docker services restart automatically after a reboot
  (`restart: unless-stopped`).

### Added
- When the server starts, it checks that the `users` table and
  `tenant_template` exist and recreates whatever is missing. `/health` shows
  the result in a new `schema` field. Set `DB_AUTO_BOOTSTRAP=false` to turn
  this off.
- `ALLOWED_HOSTS` lets the server accept extra host names, such as a LAN IP or
  a second domain. A rejected host gets an error that names this setting.
- Administrators of a self-hosted server see a notice when a new release is
  out, with its notes and the command to upgrade. Administrators are the
  emails in `ADMIN_EMAILS`, or the first registered account when that is
  empty. `UPDATE_CHECK_ENABLED=false` turns the check off.
- The desktop app asks before installing an update (现在更新 / 稍后) and shows
  a dialog if the install fails. It writes a `desktop.log` in the system log
  folder.
- The installer can run without a checkout:
  `curl -fsSL https://github.com/sweetcornna/university-helper/releases/latest/download/deploy_server.sh | bash -s -- ...`
  downloads the matching release and installs it. New options:
  `--admin-email` and `--allowed-hosts` (`-AdminEmail` / `-AllowedHosts` in
  PowerShell).
- `GET /api/v1/runtime` tells the web app whether it runs as the desktop build
  or the multi-user server.
- Zhihuishu QR login can be cancelled.

### Changed
- Redesigned web interface (学道 workbench).
- Stricter input checks for Chaoxing sign-in and course requests; photo
  uploads are limited to 5 MB.
- Desktop download files are named `xuedao_<version>_<platform>_<arch>`, for
  example `xuedao_1.4.7_windows_x64-setup.exe`.

### Release
- A release in this repository fails early without the updater signing key.
  One job builds `latest.json` after checking every signature against the
  app's public key, and publishing re-checks the live update file.

### Removed
- `docs/答辩稿.md`, an outdated presentation script.

## [1.4.6] - 2026-08-30

### Security
- Fixed the explicitly identified high-risk paths across request handling,
  notifications, OCR, backups, deployment helpers, and selected logs: targeted
  sensitive tokens and response bodies are redacted, unsafe URLs and redirects
  are rejected, and remote release/deploy inputs are validated and constrained.
- Added targeted integrity and supply-chain guardrails for shipped web assets,
  package ecosystems, container builds, and GitHub Actions dependencies.
- Audit follow-up remains for R10: 10 files and 21 log points (15 body/card,
  4 token-suffix, and 2 OTEL-endpoint points) are pending remediation.

### Reliability
- Bounded stalled network, OCR, map, QR, sign-in, and background-task work;
  stale asynchronous generations and concurrent course operations are isolated
  or cancelled instead of overwriting current state.
- Made task persistence, worker startup/shutdown, database-pool lifecycle, and
  backup publication failure-safe so errors become visible terminal outcomes.

### Release
- Hardened release promotion and deployment readiness gates, deterministic
  desktop packaging/locks, version stamping, health checks, and safe bind modes.

### Tests
- Added and tightened regression, audit, packaging, deployment, and release
  guardrails covering the security and reliability boundaries above.

## [1.4.5] - 2026-06-28

### Fixed
- Hardened the GitHub Release pipeline by splitting server and web image builds
  into independent timeout-bounded jobs, so a stuck web image build can no
  longer block the entire release indefinitely.
- Reduced release workflow token scope so GHCR package write permission is
  granted only to image build jobs.
- Ensured manual `workflow_dispatch` release runs check out the requested tag
  instead of accidentally building the dispatcher branch.
- Updated one-command deploy examples to the current release tag.

### Tests
- Added release workflow guardrails for independent image jobs, publish
  dependencies, timeout coverage, GitHub Actions cache export avoidance, job
  permissions, and manual-dispatch checkout refs.

## [1.4.4] - 2026-06-28

### Fixed
- Fixed packaged macOS desktop startup staying on the splash screen by emitting
  the sidecar readiness token only after the heavy FastAPI app import completes,
  so Tauri waits for uvicorn binding rather than Python onefile cold-start work.
- Increased the desktop shell's post-token loopback wait budget to tolerate
  slower macOS cold starts without navigating before the local backend is ready.

### Tests
- Tightened the packaged sidecar smoke test so `/health` must become reachable
  shortly after `UH_BACKEND_LISTENING`, matching the desktop shell contract.
- Added a guardrail that prevents the readiness token from being emitted before
  the ASGI app import completes.

## [1.4.3] - 2026-06-28

### Fixed
- Fixed a blank desktop window after launch by using a SPA-compatible Content
  Security Policy for the local desktop frontend while keeping API/JSON
  responses on the stricter `default-src 'none'` policy.

### Tests
- Added a regression test that verifies the bundled desktop SPA can load its own
  JavaScript/CSS assets and that API responses keep the strict CSP.

## [1.4.2] - 2026-06-28

### Fixed
- Fixed macOS desktop startup crashes caused by the Tauri shell looking up the
  sidecar with the `externalBin` path instead of the Tauri v2 Rust-side filename.
- Added macOS entitlements so the ad-hoc signed PyInstaller sidecar can load its
  embedded Python framework under hardened runtime.
- Replaced startup-path Rust panics with visible splash-screen errors and stderr
  logs, preventing recoverable desktop startup failures from becoming `abort()`
  crashes.

### Tests
- Added desktop runtime guardrails for sidecar lookup, macOS entitlements, and
  panic-free startup paths.
- The release workflow now smoke-tests the signed macOS sidecar after bundling,
  catching PyInstaller/library-validation failures before publishing.

## [1.4.1] - 2026-06-28

### Fixed
- One-command server deploy now accepts either `1.4.1` or `v1.4.1` and normalizes
  the input to GHCR's no-`v` image tags, so users following release tags no
  longer fall back to a local source build accidentally.
- The released web image healthcheck now probes `127.0.0.1` instead of
  `localhost`, avoiding false `unhealthy` status when BusyBox resolves
  `localhost` to IPv6 first.
- Background task startup failures caused by thread exhaustion now return a
  clear 503 response and mark Chaoxing/Zhihuishu tasks as terminal failed/error
  states instead of leaving them stuck pending or running.
- Zhihuishu QR-login startup errors now show the backend's actionable error
  message in the web UI.

### Changed
- README and README.zh-CN now put Quick Start first: desktop app download,
  one-command server deploy, and local development are at the top; architecture
  and technical reference sections follow below.
- Deployment docs and release-compose comments now document publishable GHCR
  image tags without a leading `v`.

### Tests
- Added clean-deploy guardrails for tag normalization, release-compose examples,
  and web image healthchecks.
- Made config and notification-provider unit tests independent of generated
  local `.env` files and machine-specific DNS/proxy behavior.

## [1.3.0] - 2026-06-24

### Added
- **题库 (answer-bank) parity with upstream + multi-题库 fallback.** Ported the
  **GO 题库** (`TikuGo`, free `q.icodef.com` search source) from
  [Samueli924/chaoxing](https://github.com/Samueli924/chaoxing) and added a
  **多题库回退** chain: `tiku_config.provider` now accepts a comma-separated,
  ordered list and the worker falls through to the next bank when one misses or
  returns a type-mismatched answer. Providers that fail to initialize (token-less
  bank, key-less LLM) are dropped from the chain automatically. A chain ending in
  an LLM keeps the AI judgement-normalization behaviour of a direct LLM selection.
- **本地缓存题库 (`LocalCache`)** provider — the frontend already listed a "本地缓存"
  option but the backend factory didn't register it (selecting it silently
  disabled answering). It now works as a real token-free, cache-only source.
- Fanya **题库来源** picker is now multi-select with explicit ①②③ fallback order;
  the default chain `言溪 → GO题库` answers even without a Token.
- **One-command deploy + prebuilt release images.**
  - `scripts/deploy_server.sh` — guided first-time deploy (Linux/macOS/WSL): detects
    Docker, generates a hardened `.env` with random secrets (`SECRET_KEY`,
    `POSTGRES_PASSWORD`, Fernet `CREDENTIAL_ENCRYPTION_KEY`), pulls images (or
    `--build` from source), starts the stack, waits for health, and scaffolds a
    host-nginx + Let's Encrypt vhost under `deploy/nginx/<domain>.conf` when a
    `--domain` is given.
  - `scripts/deploy_server.ps1` — native Windows (PowerShell + Docker Desktop)
    equivalent of the pull/up/health flow.
  - `Dockerfile.web` — bakes the built SPA into nginx, so the released stack needs
    no host-side `frontend/dist` or `npm` build.
  - `docker-compose.release.yml` — pull-and-run stack (app + web + postgres)
    referencing the GHCR images, no local build.
  - `.github/workflows/release.yml` — on a `v*` tag, builds and pushes multi-arch
    (linux/amd64 + linux/arm64) images to
    `ghcr.io/sweetcornna/university-helper-{app,web}` and cuts a GitHub Release.
- Cross-platform run guidance for Linux, macOS, Windows (PowerShell or WSL2), and Android PWA.

### Changed
- README (EN + zh-CN) gains an **Answer banks (题库)** section documenting every
  source, which need a token, and how to configure a fallback chain.
- Deployment docs now match the current Aliyun production topology:
  `8.134.33.19`, `shuake.cornna.xyz`, `docker-compose.server.yml` +
  `docker-compose.newhost.yml`, and host nginx proxying to the `web` container.
- Version metadata is synchronized across backend, frontend, setup script, and release docs.

## [1.2.1] - 2026-06-16

### Fixed
- **Service worker frozen on stale bundle (made the v1.2.0 auth-loop fix unshippable).** The nginx `location ~* \.(js|…)$` rule applied `Cache-Control: public, max-age=31536000, immutable` to the PWA control files (`sw.js`, `registerSW.js`), which have stable names. An immutable-for-a-year service worker is never re-fetched by browsers or the CDN, so clients stayed pinned to the old precached app bundle and never received the Zhihuishu auth-loop fix. Added exact-match `no-cache` locations for `/sw.js`, `/registerSW.js`, `/site.webmanifest` (content-hashed `/assets/*` stay immutable). NOTE: existing clients also need a one-time Cloudflare cache purge of `/sw.js` to pick up the new SW.

## [1.2.0] - 2026-06-16

### Added
- **Frontend UX/design overhaul (5 phases)** addressing a 131-finding audit (`docs/frontend-ux-audit.md`):
  - Unified `ToastProvider`/`useToast` notification system replacing three ad-hoc per-page mechanisms; results are now visible across tabs and announced to screen readers.
  - Wired-up **dark mode** (`ThemeProvider` + `ThemeToggle`, follows system); added `success`/`danger`/`warning` semantic tokens; migrated ~100 hardcoded colours to design tokens.
  - New shared components: `Select`, `MultiSelect` (touch-friendly, replaces native `<select multiple>`), `Toggle`, `StatusBadge`, `EmptyState`, `AppLayout`.
  - Shared app shell with brand, service switcher, theme toggle and logout-with-confirmation; nested routes + auth-based root routing.
  - Dashboard redesigned from rotating orbital bubbles to a static, accessible card grid.
  - Sign-in form decluttering (sign-type disclosure), "use current location" geolocation, cross-page Chaoxing account recall, humanized Zhihuishu config, login-method switcher.
- 60-second product-film promo GIF in the README (EN + zh-CN).
- Automated deploy: pushing to `main` builds and publishes the frontend to production via GitHub Actions.

### Fixed
- **Auth re-login loop on the Zhihuishu page** — a third-party platform 401 ("Zhihuishu not logged in" / "Please login to Chaoxing first") was misread as app-session expiry, wiping the token and bouncing the user to `/login` in a loop. `api()` now treats only the app auth layer's own 401 messages as session expiry.
- Toggle switch knob offset/overflow (now a centered, correctly-sized `Toggle` component).
- Repaired corrupted `ChaoxingSignin.jsx` formatting; aligned the register page with login; numerous a11y fixes (labels, `aria-live`, focus indicators, progress bars).

## [1.1.0] - 2026-06-16

### Fixed (round 4 — functional audit, validated against real 学习通/知到 accounts)
- **Zhihuishu course/video listing was fully broken** — Zhihuishu's `AppInterfaceSignInterceptor` now rejects unsigned requests (`code:400 "aes加密参数异常"`), so `get_course_list`/`get_video_list` returned empty. Requests are now AES-signed via the new `crypto.encrypt_secret_str()` (`secretStr` param + `HOME_KEY`) and read the response under `result` (the server moved it from `rt`). Verified live (request accepted, code 200). *(studyservice/video-list key still needs a real enrolled course to confirm.)*
- **CORS middleware order** — `CORSMiddleware` is now outermost so `tenant_isolation`'s 401 carries `Access-Control-Allow-Origin`; the SPA's session-expiry redirect fires instead of the app appearing to hang. (Supersedes the round-3 "metrics first-registered" note, which had the nesting backwards; metrics now sits outside tenant_isolation so it still counts those 401s.)
- **Chaoxing sign-in robustness** — activity-list `"data": null` no longer raises `AttributeError`; `int(None)` on `otherId/status/ifphoto` is coerced; one course's transient activity-list error no longer aborts the whole sign-in batch.
- **Chaoxing chapter progress** now reaches 100% for courses with pre-finished chapters (the done-callback fires on the already-finished early-return path).
- **Chaoxing sign-in task logs** use a stateless client-supplied cursor (was a destructive shared server cursor that blanked logs on reopen / overlapping polls).
- **Zhihuishu video watching** honors the configured speed and reacts to pause/cancel mid-video; a 0/None-duration video is surfaced as failed instead of fake-completed.
- **Zhihuishu QR refresh** — the QR regenerated after expiry is now delivered through the login-status poll and re-rendered.
- **Zhihuishu auto-answer** no longer silently discards the computed answer (logs that platform submission is not yet implemented).
- **Font-map resource path** resolves package-relative (was CWD-relative → wrong directory); a shipped `resource/font_map_table.json` is now found regardless of process CWD.
- **Answer-title OCR** gate now triggers for any OCR backend (external vision / HTTP endpoint), not only local Paddle OCR.
- **Rate limiter** DB round-trip on `/auth/login` and `/auth/register` is offloaded via `asyncio.to_thread` so it no longer blocks the async event loop.

### Added (round 3 — architectural foundations for previously-deferred items)
- **PWA** via `vite-plugin-pwa` — service worker + precache for hashed static assets, `NetworkOnly` policy for `/api/*` to keep tenant-scoped data uncached; build produces `dist/sw.js` and `dist/workbox-*.js`.
- **TypeScript foundation** — `frontend/tsconfig.json` with `allowJs: true`, strict mode, path alias `@/*`. New modules can be `.ts`/`.tsx`; existing `.jsx` keeps compiling unchanged. Shared API contract typings live in `frontend/src/types/api.d.ts`.
- **`app/core/session_store.py`** — pluggable key/value session store. `InMemorySessionStore` (default, behavior-equivalent to today) + `RedisSessionStore` (auto-selected when `REDIS_URL` is set). First step toward sharing `ChaoxingSigninManager` state across workers without an in-place rewrite.
- **Redis service in compose** — profile-gated (`docker compose --profile redis up -d redis`); 256 MB LRU cache, no persistence. App reads `REDIS_URL` to opt in.
- **`scripts/migrate_tenants.py`** — loops `users.tenant_db_name` and runs `alembic upgrade head` against each tenant DB. Supports `--dry-run` and `--only`, skips missing DBs with a warning, exits non-zero on any failure.
- **OpenTelemetry tracing** — `app/core/tracing.py`, env-flagged: when `OTEL_EXPORTER_OTLP_ENDPOINT` is set it wires `FastAPIInstrumentor` + best-effort psycopg2/requests/httpx instrumentors. Silently no-ops when the SDK isn't installed.

### Changed (simplify-skill review fixes)
- `metrics.py` counter is now bounded — keyed by `request.scope["route"].path` (templated, not raw URL), capped at `_MAX_KEYS=2000`, overflow buckets into `"_other_"`.
- `request_metrics_middleware` moved to first-registered so it is outermost and sees `tenant_isolation` 401s.
- `auth_service.login_user` is now async — DB roundtrip and `verify_password` both offloaded via `asyncio.to_thread`.
- `auth_service._insert_user_row` dropped the redundant pre-INSERT SELECTs — UNIQUE constraint + `UniqueViolation` analysis already identifies the conflicting field. Saves 2 DB round-trips per registration.
- Tenant pool eviction rewritten with `_TenantPoolEntry` dataclass; `pool.getconn()/putconn()` moved outside `_tenant_lock` so the outer lock only covers map mutation + refcount.
- `PUBLIC_ROUTES` lookup is now a module-level `frozenset` (was re-built per request).
- CORS production validation moved from module top level into `lifespan` (single "startup gates" place).
- `configure_logging()` moved from module import to `lifespan` — no log side effects during pytest collection.
- `/health` skips the no-op `COMMIT` round-trip via `autocommit=True`.
- `AuthExpiredListener` now uses one stable subscription + ref instead of re-subscribing on every navigation.
- `_get_cipher` no longer crosses module boundaries — `credential_crypto.init_cipher()` is the public entry.
- `create_access_token` computes `now.timestamp()` once.
- `RouteFallback` uses lucide `Loader2` instead of hand-rolled SVG.
- `api.js` no longer remaps `AbortError` to "请求超时" when caller passed their own `signal`.
- Inline `isAuthenticated()` checks removed from `Dashboard`/`ChaoxingSignin`/`Zhihuishu` — `PrivateRoute` covers them.

### Added
- Multi-stage `Dockerfile.server`; final image runs as non-root (uid/gid 10001), tini as PID 1, read-only rootfs with tmpfs `/tmp`, dropped capabilities, `no-new-privileges`.
- Root `.dockerignore` to keep `.git`, `node_modules`, `.env*`, docs and `_legacy` scripts out of the build context.
- Security response-headers middleware in FastAPI: `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, `Content-Security-Policy`, conditional HSTS.
- Frontend `ErrorBoundary`, `PrivateRoute`, `RouteFallback`, `NotFound` route, and `AuthExpiredListener` that reacts to 401s and redirects with a `from` state for round-trip return.
- Lazy `BaiduMapPickerModal` import (~150 KB pulled only when the picker opens).
- Web manifest, SVG favicon, theme-color and OG meta in `index.html`.
- Backend `app/core/logging_setup.py` — single dictConfig pipeline, optional JSON formatter via `LOG_FORMAT=json`, loguru records bridged into stdlib.
- Alembic wired: `alembic.ini`, `env.py` reading `MAIN_DB_*` env vars, idempotent baseline migrations (`CREATE … IF NOT EXISTS`).
- nginx rate-limit zones (`/api/v1/auth/login` 5r/min, `/api/` 20r/s, per-IP conn cap), modern CSP, `server_tokens off`.
- CI: split lint · type · test · build · trivy scan; CodeQL workflow; Dependabot for pip/npm/actions/docker; CodeOwners; issue & PR templates; `.github/SECURITY.md`.
- `.pre-commit-config.yaml` (ruff, prettier, gitleaks).
- `pyproject.toml` rewritten under PEP 621 with `[tool.ruff]`, `[tool.mypy]`, `[tool.pytest.ini_options]`, `[tool.coverage]` blocks.
- `scripts/db_backup.sh` now supports `age` encryption (`AGE_RECIPIENT`/`AGE_RECIPIENT_FILE`); refuses to write plaintext `.env` snapshots without `ALLOW_UNENCRYPTED=1`.
- `scripts/hotfix_publish.sh` now supports SSH-key auth (`SSH_KEY=`) and prefers it over the sshpass fallback (which now uses `accept-new` host-key policy).

### Changed
- Postgres in `docker-compose.server.yml` tuned: `max_connections=300`, `shared_buffers=128MB`, `work_mem=8MB`, `effective_cache_size=384MB`, `wal_compression=on`, `log_min_duration_statement=500ms`.
- Database init reorganized: `00-schema.sql`, `01-create_tenant.sql`, `02-bootstrap-tenant-template.sh` (creates the `tenant_template` DB and applies its schema from `templates/`), so the docker-entrypoint never pollutes `main_db` with the tenant template.
- `users.created_at/updated_at` switched from naive `TIMESTAMP` to `TIMESTAMPTZ DEFAULT NOW()`.
- `auth_service.register_user` now runs all sync DB work via `asyncio.to_thread` (matches `login_user`); bcrypt hashing also offloaded so the event loop stays responsive.
- `app/config.py` migrated to Pydantic v2 `SettingsConfigDict` + `field_validator`; `SECRET_KEY` validated for length ≥ 16; `BCRYPT_ROUNDS` and `ENV` exposed as settings.
- `app/main.py`: removed misleading "CSRF protection" comment over `TrustedHostMiddleware`; eager `_get_cipher()` call at startup so missing `CREDENTIAL_ENCRYPTION_KEY` fails fast in production; `/health` no longer leaks the raw pool connection.
- `frontend/utils/api.js`: typed `ApiError`, 401-with-token now triggers a `auth:expired` CustomEvent so the SPA can redirect via React Router without coupling `api.js` to routing.
- Vite `BaiduMapPickerModal` no longer fetches marker icons from `unpkg`; assets bundled via `leaflet/dist/images/*` imports.
- `Makefile`, `scripts/setup.sh`, `scripts/test.sh` rewritten to target the real stack (`docker-compose.server.yml`, no redis service) and use docker compose v2.
- Frontend `package.json` renamed from `easy-learning-frontend` to `university-helper-frontend`.
- Frontend ESLint config: disabled `react/prop-types` (project doesn't use PropTypes), enabled `react/react-in-jsx-scope: off` for new JSX runtime, fixed mis-deps in `ChaoxingFanya.jsx`.

### Removed
- Unused `zustand` dependency from `frontend/package.json`.
- `scripts/deploy.sh` and `scripts/backup.sh` moved to `scripts/_legacy/` (referenced non-existent compose services and would overwrite prod `.env`).
- `app/main.py` legacy `from app.db.session import get_main_db_connection, _get_main_pool` (replaced by context-managed `get_db_session`).

### Security
- Container hardening: non-root, read-only rootfs, capability drop, `no-new-privileges`.
- nginx: rate-limit `/api/v1/auth/login` to 5r/min per IP; drop deprecated `X-XSS-Protection`; add CSP and Permissions-Policy.
- Backup script encrypts dumps and refuses plaintext `.env` snapshots by default.
- CI: CodeQL (python + javascript), Trivy image scan, Bandit, `npm audit` for high+ severity.
- `CREDENTIAL_ENCRYPTION_KEY` enforced at startup (was lazy, surfaced only on first credential op).

## [1.0.0] - 2024-01-01
Initial release with core authentication features.
