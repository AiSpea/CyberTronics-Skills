---
name: vibecoding-github-cloudflare
description: Guide teammates from idea to deployment-ready projects on GitHub and Cloudflare Pages. Use when starting a new VibeCoding project and needing preflight checks, GitHub/Cloudflare login verification, project naming, repo creation under AiSpea, dev/prod branch setup, and automatic deployment URLs.
---

# Vibecoding Github Cloudflare

Execute this skill to bootstrap a new project with reliable defaults and minimal manual steps.

## Default assumptions

- Use GitHub organization `AiSpea` unless the user specifies another org.
- Use Cloudflare Pages for automatic deployments from GitHub.
- Use `main` as production branch and `dev` as development preview branch.
- Keep operations non-destructive and report exact URLs at the end.

## Workflow

### 1. Collect product inputs

Ask for:

- Product goal and target users.
- App type (static page, framework app, or full-stack).
- Repo visibility (`private` or `public`).
- Preferred project name (or propose 3 naming options).

If user has no name, generate names in this format:

- Repo name: lowercase kebab-case (example: `ai-coach-dashboard`).
- Product title: human-readable title case.

### 2. Run preflight checks

Run from this skill directory:

```bash
scripts/preflight-check.sh
```

If authentication is missing, run:

```bash
gh auth login
wrangler login
```

If Wrangler is not globally installed, run:

```bash
npx wrangler login
```

Continue only when both values are present:

- `github_auth=logged_in`
- `cloudflare_auth=logged_in`

### 3. Scaffold the initial project

Use the framework path when the user explicitly requests a framework:

```bash
npm create cloudflare@latest <project-name>
```

Select Pages-oriented options and skip immediate deployment until the repo is ready.

Use the deterministic static starter otherwise:

```bash
scripts/bootstrap-static.sh <project-dir> "<app-title>" "<subtitle>"
```

### 4. Create GitHub repo and push code

```bash
scripts/create-github-repo.sh <project-dir> AiSpea <repo-name> <private|public>
```

The script performs these operations:

- Initialize git and create the first commit.
- Create remote repo under `AiSpea`.
- Push `main`.
- Create and push `dev`.

### 5. Configure Cloudflare automatic deployment

Follow `references/cloudflare-pages-git-flow.md` to connect repo and enable auto deploy:

- Connect `AiSpea/<repo-name>` to Cloudflare Pages.
- Set production branch to `main`.
- Use `dev` for preview deployments.

Expected behavior:

- Every push to `dev` updates preview.
- Every push to `main` updates production.

### 6. Return launch summary

Always return:

- Local project path.
- GitHub repo URL.
- Production URL.
- Development preview URL (or the latest preview URL).
- Branch strategy (`dev` -> preview, `main` -> production).

Use this format:

```text
Project: <title>
Repo: https://github.com/AiSpea/<repo-name>
Local: <absolute-path>
Production: https://<project>.pages.dev
Development: https://dev.<project>.pages.dev
Branches: dev (preview), main (production)
```

## Failure handling

- If `gh` or `wrangler` is missing, install CLI before proceeding.
- If repo already exists, re-use it and push local `main`/`dev`.
- If the `dev` alias URL is unavailable, return the latest preview URL from Deployments.
