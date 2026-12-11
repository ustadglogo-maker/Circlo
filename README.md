# Circlo

Mobile-first social network foundation. The current milestone contains the admin Revenue, Ads and Reach area.

## Stack

- Cloudflare Pages Functions
- Cloudflare D1: `circlo-db`
- Cloudflare R2: `circlo-media`
- React + Vite + TypeScript
- Cloudflare Access JWT for admin API authorization

## Local development

```sh
npm install
npm run dev
```

## Build

```sh
npm run build
```

## Cloudflare bindings

Configure the Pages project with:

- D1 binding name: `DB`, database: `circlo-db`
- R2 binding name: `MEDIA`, bucket: `circlo-media`

The D1 database migration is in `migrations/0001_initial_schema.sql`.

## Protect admin endpoints

Create a Cloudflare Access self-hosted application protecting only `/api/admin/*`. Configure the Pages environment variables:

- `ACCESS_TEAM_DOMAIN`: your Cloudflare Access team domain, for example `team-name.cloudflareaccess.com`
- `ACCESS_AUD`: the Access application's audience tag

Only users whose email matches an active row in `users` and who have the `admin` or `owner` role in `user_roles` can use admin endpoints. Do not trust role, revenue, reach or budget values sent by the browser.

Do not place API tokens or payment secrets in Vite variables or source control.

## Current limitations

- Authentication/login is intentionally not implemented or changed in this milestone.
- The first owner/admin account must be provisioned through a trusted server-side process after the account exists.
- Admin endpoints are not usable until Cloudflare Access is configured and the admin user/role is provisioned.
- Campaign review currently covers approve/reject. Billing, impressions, click validation and campaign delivery are later server milestones.
- The client cache stores only server responses for fast display; it is not the persistence layer for user-created content.