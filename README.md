<p align="center">
  <a href="https://openinary.dev" target="_blank" rel="noopener">
    <img src="https://i.imgur.com/P5Qfm65.png" alt="Openinary — Self-hosted Cloudinary Alternative" width="480" />
  </a>
</p>

<h3 align="center">The open-source, self-hosted alternative to Cloudinary</h3>

<p align="center">
  On-the-fly image &amp; video transformations · S3-compatible storage · Admin dashboard
</p>

<p align="center">
  <!-- Railway Deploy -->
  <a href="https://railway.com/deploy/openinary" target="_blank" rel="noopener">
    <img src="https://railway.com/button.svg" alt="Deploy on Railway" height="36" />
  </a>
</p>

> **📦 Last version tested**: [v0.10.0](https://github.com/openinary/openinary/releases/tag/v0.10.0) (November 25, 2026)

<p align="center">
  <a href="https://github.com/openinary/openinary/actions/workflows/basebuild.yml" target="_blank" rel="noopener">
    <img src="https://github.com/openinary/openinary/actions/workflows/basebuild.yml/badge.svg" alt="Build Status" />
  </a>
  <a href="https://hub.docker.com/r/openinary/openinary" target="_blank" rel="noopener">
    <img src="https://img.shields.io/docker/pulls/openinary/openinary.svg?logo=docker&label=Docker+Pulls" alt="Docker Pulls" />
  </a>
  <a href="https://github.com/openinary/openinary/blob/main/LICENSE" target="_blank" rel="noopener">
    <img src="https://img.shields.io/badge/license-AGPL--3.0-blue.svg" alt="License: AGPL-3.0" />
  </a>
  <a href="https://docs.openinary.dev" target="_blank" rel="noopener">
    <img src="https://img.shields.io/badge/docs-openinary.dev-7C3AED?logo=gitbook" alt="Documentation" />
  </a>
</p>

---

## ✨ What is Openinary?

[Openinary](https://github.com/openinary/openinary) is a **self-hosted media processing platform** — a powerful open-source alternative to Cloudinary. It lets you deliver perfectly optimized images and videos through simple URL-based transformations, without paying per-transformation fees.

Deploy it once on Railway — the template creates the app, a persistent volume and an S3-compatible Railway Bucket for you — and start transforming media instantly.

### Features

- 🖼️ **Image transformations** — resize, crop, convert, optimize (WebP, AVIF, JPEG, PNG)
- 🎬 **Video processing** — resize, compress, clip, thumbnail extraction, format conversion
- ☁️ **S3-compatible storage** — a Railway Bucket is created and wired automatically; also works with AWS S3, Cloudflare R2, Wasabi, MinIO, DigitalOcean Spaces
- ⚡ **Smart caching** — processed media is cached and served at edge speed
- 🔒 **Authentication** — built-in admin dashboard with API key management
- 🐳 **Docker-native** — one image, zero dependencies
- 🚀 **URL-based API** — no SDK required, works from any language or framework

---

## 🚀 One-Click Deploy

Click the button below to deploy Openinary to Railway in under 2 minutes:

<p>
  <a href="https://railway.com/deploy/openinary" target="_blank" rel="noopener">
    <img src="https://railway.com/button.svg" alt="Deploy on Railway" height="44" />
  </a>
</p>

**What the template creates for you:**

| Resource | Purpose |
|---|---|
| **Openinary App** service | Nginx + API + admin dashboard, public domain on port 3000, healthcheck on `/health` |
| **Volume** at `/app/data` | SQLite database (admin, API keys) and generated secrets |
| **Railway Bucket** | S3-compatible storage for your originals and transformed media, already connected |
| **Secrets** | `BETTER_AUTH_SECRET` and `API_SECRET` generated once by Railway |

No variables to fill in. Click deploy and wait for the green check.

> **After deploying**, visit `https://your-app.up.railway.app/setup` to create your admin account.

---

## ⚙️ Post-Deploy Setup (3 steps)

1. **Open your app URL** — Railway provides it automatically after deploy
2. **Visit `/setup`** — create your admin account (only available once, on first run)
3. **Upload media or generate an API key** — use the dashboard, or go to your profile → API Keys → Create Key

That's it. Your Openinary instance is ready to process media! 🎉

> 💡 Prefer not to use the `/setup` page? Set `OPENINARY_ADMIN_EMAIL`, `OPENINARY_ADMIN_PASSWORD` and `OPENINARY_ADMIN_NAME` before the first deploy and the admin account is created automatically.

> 🔗 Using a custom domain? Set `BETTER_AUTH_URL=https://your-domain.com` (no trailing slash) and redeploy, otherwise login redirects go to the Railway domain.

---

## 📸 URL Transformation Examples

Openinary uses a URL-based API. Just prepend `/t/<params>/` to your media path.

### Images

```bash
# Resize to 800×600 and convert to WebP
GET /t/w_800,h_600,f_webp,q_80/photo.jpg

# Smart crop with face detection
GET /t/w_400,h_400,c_fill,g_face/portrait.jpg

# Convert to AVIF with quality optimization
GET /t/w_1200,h_800,f_avif,q_80/banner.jpg

# Aspect ratio with auto-detection
GET /t/ar_16:9,g_auto,w_1920,h_1080/hero.jpg

# Thumbnail (small, WebP, fast)
GET /t/w_400,f_webp/path/to/image.png
```

### Videos

```bash
# Resize + web-optimized compression
GET /t/w_1280,h_720,q_75/video.mp4

# Full HD with format conversion
GET /t/w_1920,h_1080,f_mp4/video.mov

# Extract a clip (10s to 30s)
GET /t/so_10,eo_30/interview.mp4

# Thumbnail frame at 5 seconds as AVIF
GET /t/w_800,h_450,so_5,f_avif/video.mp4

# Lightweight preview (low quality, small file)
GET /t/w_480,h_270,q_50/demo.mp4
```

---

## ☁️ S3 Storage

### Railway Bucket (default)

The template creates a Railway Bucket and connects it with variable references, so **you don't need to configure anything**:

```env
STORAGE_BUCKET_NAME=${{Bucket.BUCKET}}
STORAGE_ACCESS_KEY_ID=${{Bucket.ACCESS_KEY_ID}}
STORAGE_SECRET_ACCESS_KEY=${{Bucket.SECRET_ACCESS_KEY}}
STORAGE_ENDPOINT=${{Bucket.ENDPOINT}}
STORAGE_REGION=${{Bucket.REGION}}
```

> 📁 Since v0.10.0, Openinary stores media under a `public/` prefix in the bucket (`public/photo.jpg` is served at `/t/.../photo.jpg`). If you point Openinary at an existing bucket where files live at the root, set `STORAGE_PREFIX=""`.

### Bring your own provider

Openinary works with **any S3-compatible storage provider**. Replace the bucket variables on the Openinary App service with your provider's values:

### Cloudflare R2

```env
STORAGE_REGION=auto
STORAGE_ACCESS_KEY_ID=your_r2_access_key
STORAGE_SECRET_ACCESS_KEY=your_r2_secret_key
STORAGE_BUCKET_NAME=your-bucket-name
STORAGE_ENDPOINT=https://YOUR_ACCOUNT_ID.r2.cloudflarestorage.com
STORAGE_PUBLIC_URL=https://your-custom-domain.com
```

### Wasabi

```env
STORAGE_REGION=us-east-1
STORAGE_ACCESS_KEY_ID=your_wasabi_access_key
STORAGE_SECRET_ACCESS_KEY=your_wasabi_secret_key
STORAGE_BUCKET_NAME=your-bucket-name
STORAGE_ENDPOINT=https://s3.wasabisys.com
STORAGE_PUBLIC_URL=https://s3.wasabisys.com/your-bucket-name
```

### AWS S3

```env
STORAGE_REGION=us-east-1
STORAGE_ACCESS_KEY_ID=your_aws_access_key
STORAGE_SECRET_ACCESS_KEY=your_aws_secret_key
STORAGE_BUCKET_NAME=your-bucket-name
STORAGE_PUBLIC_URL=https://your-bucket-name.s3.us-east-1.amazonaws.com
```

### MinIO / DigitalOcean Spaces / Other

```env
STORAGE_REGION=us-east-1
STORAGE_ACCESS_KEY_ID=your_access_key
STORAGE_SECRET_ACCESS_KEY=your_secret_key
STORAGE_BUCKET_NAME=your-bucket-name
STORAGE_ENDPOINT=https://your-s3-compatible-endpoint.com
STORAGE_PUBLIC_URL=https://your-cdn-or-bucket-url.com
```

---

## 🔧 Environment Variables

All required variables are pre-filled by the template. You only need to touch these to customize your instance.

### 🔐 Authentication

| Variable | Template default | Description |
|---|---|---|
| `BETTER_AUTH_SECRET` | `${{secret(64)}}` | 🔐 Secret for auth sessions. If left empty, it is generated on first boot and persisted in `/app/data/.better_auth_secret`. |
| `BETTER_AUTH_URL` | `https://${{RAILWAY_PUBLIC_DOMAIN}}` | 🔗 Public URL of the instance (no trailing slash). Change it if you add a custom domain. |
| `API_SECRET` | `${{secret(64)}}` | 🔏 Secret for signed (authenticated) delivery URLs. If empty, generated and persisted in `/app/data/.api_secret`. |
| `OPENINARY_ADMIN_EMAIL` / `OPENINARY_ADMIN_PASSWORD` / `OPENINARY_ADMIN_NAME` | — | Optional. Creates the admin account on first boot instead of using `/setup`. |

### 🪣 Storage (S3-compatible)

| Variable | Template default | Description |
|---|---|---|
| `STORAGE_BUCKET_NAME` | `${{Bucket.BUCKET}}` | Bucket name |
| `STORAGE_ACCESS_KEY_ID` | `${{Bucket.ACCESS_KEY_ID}}` | Access key |
| `STORAGE_SECRET_ACCESS_KEY` | `${{Bucket.SECRET_ACCESS_KEY}}` | Secret key |
| `STORAGE_ENDPOINT` | `${{Bucket.ENDPOINT}}` | S3 endpoint (required for any non-AWS provider) |
| `STORAGE_REGION` | `${{Bucket.REGION}}` | Region (`auto` for R2) |
| `STORAGE_PUBLIC_URL` | — | Optional public/CDN URL of the bucket |
| `STORAGE_PREFIX` | `public` | Key prefix for media. Set to `""` to use the bucket root. |

### ⚙️ Optional tuning

| Variable | Default | Description |
|---|---|---|
| `CORS_ORIGIN` | — | Allowed origins for browser requests to the API |
| `MAX_FILE_SIZE_MB` | — | Max upload size |
| `ALLOW_REMOTE_SOURCE` | — | Allow transforming media from remote URLs |
| `PUBLIC_RATE_LIMIT_MAX` / `PUBLIC_RATE_LIMIT_WINDOW_MS` | — | Rate limit for public transformation routes |
| `LOG_LEVEL` | — | API log level (`info`, `debug`, …) |
| `OPENINARY_TELEMETRY` | — | Set to `false` to disable anonymous telemetry |

---

## 🏗️ Architecture

This template uses the **official `openinary/openinary` Docker image** — a single container running:

- **Nginx** — reverse proxy, routes `/api` and `/` traffic
- **Openinary API** — media transformation engine (Node.js + FFmpeg)
- **Openinary Web** — admin dashboard (Next.js)
- **SQLite** — local database for auth (persisted via Railway volume)

This repo adds a small entrypoint wrapper (`startup.sh`) on top of the official image. It fills in `BETTER_AUTH_SECRET`, `API_SECRET` and `BETTER_AUTH_URL` when they are missing (persisting the secrets in the volume so redeploys don't log you out), then hands off to the image's original start command.

For production workloads, Railway's persistent volumes keep your data safe across deploys.

---

## 💾 Persistent Volume (Required)

> ⚠️ **This volume is required.** Without it, your admin account, API keys and all metadata are **wiped on every redeploy**.

| Mount Path | Purpose |
|---|---|
| `/app/data` | SQLite database (admin accounts, API keys, metadata) and auto-generated secrets |

The one-click template creates this volume for you. If you're deploying manually via the Railway dashboard:
1. Go to your service → **Volumes** tab
2. Click **Add Volume**
3. Set the **Mount Path** to `/app/data`
4. Save and redeploy

---

## 📚 Resources

| Link | Description |
|---|---|
| [📖 Documentation](https://docs.openinary.dev) | Full Openinary docs |
| [🐙 GitHub Repository](https://github.com/openinary/openinary) | Source code & issues |
| [🐳 Docker Hub](https://hub.docker.com/r/openinary/openinary) | Official Docker image |
| [🚂 Railway Docs](https://docs.railway.com) | Railway platform docs |
| [🐦 Twitter / X](https://x.com/initflorian) | Updates from the creator |

---

## 🏷️ Supported Docker Version

This template is **tested and verified** with **openinary/openinary:v0.10.0** (November 25, 2026).

📦 [Release Notes](https://github.com/openinary/openinary/releases/tag/v0.10.0) · [All Releases](https://github.com/openinary/openinary/releases)

> ⚠️ To update to a newer version: check the [releases page](https://github.com/openinary/openinary/releases) and update the `FROM` line (and `ENV IMAGE_TAG`) in `Dockerfile`. Don't add an `IMAGE_TAG` variable in Railway — the version is pinned in the Dockerfile on purpose.

### Troubleshooting

| Symptom | Fix |
|---|---|
| Deploy fails healthcheck | Make sure the service has no custom **Start Command** and the healthcheck path is `/health` (not `/`, which answers 307). |
| Login redirects to `localhost` or the wrong domain | Generate a public domain (Settings → Networking) or set `BETTER_AUTH_URL`, then redeploy. |
| Admin account gone after redeploy | The volume at `/app/data` is missing. Add it and run `/setup` again. |
| `File not found` on `/t/...` | Since v0.10.0 originals live under `public/` in the bucket. Upload via the dashboard, or set `STORAGE_PREFIX=""` for root-level files. |

---

## 📄 License

This **Railway template** is licensed under the [MIT License](LICENSE).

**Openinary** itself is licensed under [AGPL-3.0](https://github.com/openinary/openinary/blob/main/LICENSE).

---

<p align="center">
  Made with ❤️ for the self-hosted community &nbsp;·&nbsp;
  <a href="https://railway.com/deploy/openinary">Deploy on Railway</a>
</p>
