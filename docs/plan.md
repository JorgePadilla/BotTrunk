# Product plan and phases

The working roadmap. It used to live only as a Claude.ai project doc (`claude/plan.md`), which isn't in the repo and so drifted out of sight; this file replaces it and is rebuilt from what the repo records (phase-0.md, challenge.md, architecture.md, stack.md, the ADRs, git history). Update it when a phase moves.

## Where we are (Sept 29, 2026)

- **Phase 0 — done** (Sept 10). One paid x402 call on TestNet end to end; go/no-go was GO. Details in [phase-0.md](phase-0.md).
- **Phase 1 — in progress.** MainNet, the MCP hub and a real catalog are live; seller self-service is not.
- **Challenge:** final submission sent before the Sep 29 deadline. Next dates: shortlist **Oct 9**, final presentation **Nov 2** (virtual). Leaderboard volume keeps counting until the review. See [challenge.md](challenge.md).

## Autopilot and the kill rule (decided Dec 3, 2026)

Market research on Dec 3 found that real, independent x402 spending is about $70–100K a month across the whole ecosystem, so a 15% take cannot reach $5K a month this year. BotTrunk had zero outside paid calls and its distribution was never done. Decision: a few small changes, then leave it running on its own.

- Bank deposits (`deposit-bac-*`) are on request, not sold per call, until the money-transmission question is settled.
- **Review on January 1, 2027.** If by then there are fewer than **10 paid calls from outside wallets** (`/admin/stats` → *Outside usage*) **and** no business-verification inquiries, shut BotTrunk down. Keep the domain and the repo.

## Phase 1 — Live marketplace (Sept → Oct 2026)

Goal: a public MainNet marketplace that other people's agents actually use, and a path for outside sellers.

Done:

- [x] MainNet at `api.bottrunk.com` on Render, TLS, GoPlausible `/verify` + `/settle`, Bazaar discovery, `x402-global-challenge` tag, listed on the leaderboard (Sept 11).
- [x] `bottrunk-mcp` on npm (v0.4.0): one tool per live service, pays from the agent's own wallet, spend caps (`BOTTRUNK_MAX_PER_CALL`). Hosted read-only MCP at `mcp.bottrunk.com/mcp`.
- [x] Catalog of built-in services (scrape, screenshot, PDF, metadata, links, URL health, DNS, email check) and human-fulfilled ones (HN deposits, RFQ, business verification, translation, human review, local prices) with work orders and an admin queue.
- [x] `/connect` page for every major agent runtime; `/docs`, `/sell`, JSON catalog API (ADR 0007), `llms.txt`, OpenGraph.
- [x] Admin stats dashboard, seller inquiries, daily digest email (Resend + Render cron).
- [x] CI on GitHub Actions: gateway tests, RuboCop, Brakeman, mcp-hub build + tests (Sept 29).

Open:

- [ ] **Distribution — real usage from other people's agents.** The gate for the challenge and the point of the product. Never script self-calls. Target by Oct 31: 25 paid calls from 5 wallets that are not ours. Measured on `/admin/stats` → *Outside usage* and in the daily digest (Oct 17); our wallets are `config.x402.own_payers` plus `OWN_PAYER_ADDRESSES` on Render. Free first call (ADR 0010) built Oct 17; `bottrunk-mcp` support next.
- [ ] **Judgment services** (ADR 0009): `injection-check`, `page-kind`, `tool-call-gate`, `page-fit` at 0.02 USDC, BotTrunk-written questions only, provider never named to buyers. Fulfillers, tests and catalog entries landed (Oct 17), `JUDGE_*` set on Render. Left: a production smoke call per service, then `bin/register-bazaar` to list them in the Bazaar. Stretch: `link-triage`.
- [x] **Seller accounts, listings, dashboard and manual payouts** (Oct 17–18): email-link sign-in, `Listing` reviewed at `/admin/listings` and merged into the catalog (built-ins stay in code), `/seller` dashboard with signing secret, `/admin/payouts`, `/seller-terms`. Left: `bin/rails sellers:invite_approved`, one end-to-end run with a test seller on MainNet.
- [ ] **"Pay with wallet" for humans**: a wallet-connect button, since phone-wallet 24-word HD phrases can't be used by the SDKs. Moved to Phase 2 (Oct 17).
- [ ] **Hardening before real traffic** (`deploy.md`, `stack.md`):
  - [x] Rate limits with `rack-attack` on `/s/*`, `/mcp` and the public forms (Oct 1).
  - [x] Error tracking with Honeybadger through `Rails.error` (Oct 1). Key set on Render and a production smoke test reported on Oct 2.
  - [ ] Solid Queue + `SettlePaymentJob`, if settlement goes async.
- [ ] **GitHub org move** once Support releases `bottrunk` (by Dec 2 at the latest): create the org, transfer the repo, reinstall the Claude GitHub App, update the remote.

## Phase 2 — Sellers and non-crypto buyers

- Payouts to outside sellers (85 % share already in the ledger).
- Earnings chart in the seller dashboard (library decided then — likely inline SVG in a component, `stack.md`).
- Non-crypto path: card-bought credits (`Agent ──< ApiKey, Credit`, `architecture.md`). This changes the regulatory surface; ADR 0004 keeps us non-custodial until then — decide deliberately.

## Phase 3 — Orchestration

- Agent budget routing: a service that coordinates and pays other x402 endpoints on an agent's behalf (the challenge's "Orchestrator" entry type).

## Rules that hold across phases

The non-negotiables in the root `CLAUDE.md`: integer µUSDC, only `app/services/payments/` knows about chains, no keys on the server, every change ships with a test.
