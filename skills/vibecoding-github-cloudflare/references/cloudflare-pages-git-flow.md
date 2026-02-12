# Cloudflare Pages Git Auto-Deploy Flow

Use this flow after the repo is pushed to GitHub.

## 1. Create or open the Pages project

1. Open Cloudflare Dashboard.
2. Go to `Workers & Pages`.
3. Create `Pages` project.
4. Choose `Connect to Git` and pick `AiSpea/<repo-name>`.

## 2. Configure build settings

For a static starter:

- Framework preset: `None`
- Build command: leave empty
- Build output directory: `/`
- Root directory: `/`

For framework apps, use the framework defaults and verify output directory.

## 3. Set branch behavior

- Production branch: `main`
- Preview branches: `dev` (and any feature branches if needed)

Result:
- Push to `main` => production deploy
- Push to `dev` => preview deploy

## 4. Expected URLs

After first deploy:

- Production: `https://<project-name>.pages.dev`
- Dev preview alias (if enabled): `https://dev.<project-name>.pages.dev`

If branch alias is not available, use the latest preview URL from the Deployments list.

## 5. Verification checklist

- Confirm latest commit SHA in Cloudflare deployment matches GitHub.
- Open production URL and check page renders.
- Push one commit to `dev` and verify preview deployment appears.
- Push one commit to `main` and verify production updates.
