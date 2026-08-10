# Architecture overview

> Upload this (filled in) to the Chat project's knowledge base. This gives
> Claude enough system context to write realistic specs and flag technical
> constraints during planning — it is not a replacement for reading the
> actual code, which is Claude Code's job. Keep it to what a new senior
> engineer would want on day one, not a full design doc.

## System summary

[One paragraph: what the system is, in plain terms — e.g. "A multi-tenant
web app: a React frontend, a Node/Express API, Postgres for primary storage,
Redis for caching and job queues, deployed on [platform]."]

## Components

| Component | Responsibility | Tech |
|---|---|---|
| [e.g. Web app] | [what it does] | [e.g. React, TypeScript, Next.js] |
| [e.g. API] | [what it does] | [e.g. Node, Express, TypeScript] |
| [e.g. Worker] | [what it does] | [e.g. BullMQ + Redis] |
| [e.g. Database] | [what it stores] | [e.g. Postgres 16] |

## Data flow (primary use case)

[Walk through one representative request end to end, e.g.: "User submits the
export form → API validates the request → job enqueued in Redis → worker
reads from Postgres, writes CSV to S3 → user gets a notification with a
signed download link." A numbered list or simple diagram works well here.]

## External dependencies

- [e.g. Stripe — billing]
- [e.g. SendGrid — transactional email]
- [e.g. Auth0 — authentication]

## Key architectural decisions

Short entries, not full ADRs — link to the real ADR if one exists.

- **[Decision]:** [e.g. "Multi-tenancy via a `tenant_id` column, not separate
  schemas or databases."] — [one-line reason, e.g. "Simpler migrations at our
  current scale; revisit past ~500 tenants."]
- **[Decision]:** [...]

## Deployment

[e.g. "Frontend on Vercel, API on [platform], deployed on merge to `main`
via GitHub Actions. Staging mirrors prod infra at smaller scale."]

## Known limitations / tech debt

[Things worth knowing before proposing a design that assumes they don't
exist — e.g. "No read replicas yet, so heavy reports run against primary,"
or "Background jobs aren't idempotent — retries can double-send emails."]
