# Digital product factory: Good Vibes to Go

Configuration for the `digital-product-factory` skills in this repo. Written by `/setup-factory`; edit by hand or run it again. No secrets in this file.

## People

Accountabilities, not job titles: who holds each one is the team's working agreement.

| Role | Who |
|---|---|
| Starts each step | Julia |
| Product owner accountability (priority, impact) | Julia; decides alone |
| Approves specs | Julia |
| Accepts on staging | Julia (customer-facing text: Julia) |
| Gives the go to merge and release | Julia |
| Merges and releases after the go | the agent |
| Merge to staging | after the go |
| Standing go: spec | after a go |
| Standing go: implement | after the spec approval |
| Technical cards without spec review | allowed, Julia waives it per card |
| Unaccepted cards on staging, max | 1 |
| WIP limit in refinement | none |
| WIP limit in delivery | 1 card |
| Agents or chats | one chat (control room and card work in the same chat) |
| Sets release tags | the agent |

Address line in posts: `(Julia)`. Agent messages start with `[Claude via Julia]`.

## Story map

| | |
|---|---|
| Tool | Miro |
| Board | https://miro.com/app/board/uXjVEDo3PXQ=/ |
| Frame | Story Map Good Vibes to Go (3458764693183409976) |
| Bands (slices) | Walking Skeleton = milestone "Walking Skeleton"; Workshop 15.12. = milestone "Workshop 15.12."; Später = milestone "Später" |
| Columns (steps) | Briefkasten anlegen, Beitreten, Fanpost schreiben, Warten, Gemeinsam öffnen, Moderieren; non-functional column: Qualität |
| Card title | `NN - Kurzer Titel` |
| Card number | taken from the GitHub issue number |
| Order of work | slices top to bottom, within a slice columns left to right, within a column from the top |
| Colors | live `#8fd14f`, in progress `#ff8c00`, open `#c4c4c4`, open question pink |
| Layout notes | frame 2944 x 1084 at 0,0; columns 380 px apart, first card x = 282 (frame-relative); bands: Walking Skeleton y 176-436, Workshop 15.12. y 468-760, Später y 792-1052; cards 320 x 88, first card 16 px below the band top, then 24 px gaps |

## Tracker

| | |
|---|---|
| Tool | GitHub Issues |
| Team / project | issues of the repo below |
| Issue key in commits | `Refs #NN` (or `Closes #NN` in the pull request) |
| Labels | non-functional: "qualität"; open question: "offene frage"; bug: "bug" |
| Statuses | GitHub's own issue statuses (REST, header `X-GitHub-Api-Version: 2026-03-10`) |

| Status | Status category | Kanban term | Queue / activity |
|---|---|---|---|
| Backlog | captured | first status | |
| Todo | ready for delivery | input queue | queue |
| In progress | in delivery | commitment point | activity |
| In review | in review | Ready for Review | queue |
| Done | done | delivery point | |
| Not planned | canceled | discard / abort | |

## Chat

| | |
|---|---|
| Tool | Slack (workspace learndeeper) |
| Channels | refinement: #workshop-widgets (C0CR9NYAPE3); specs, review, release: #workshop-widgets (C0CR9NYAPE3); team decisions: #workshop-widgets (C0CR9NYAPE3) |
| Thread rule | one short post per card, everything else in its thread |
| Thread reply opener | `_Kurz gesagt:_` |

## Code and environments

| | |
|---|---|
| Repo | kuemmelHH/good-vibes-to-go |
| Stack | static site (`index.html`, `config.js`), Bootstrap 5.3 via CDN, Supabase (Postgres functions in `supabase-setup.sql`), no build step |
| Stack skills | digital-product-factory:story-first, digital-product-factory:rspec (RSpec + Capybara against the static page, Supabase calls stubbed in specs; SQL specs against a local Postgres) |
| Branch per card | `feature/NN-short-name` from `main` |
| Merge style | squash |
| Staging | branch `main`, https://kuemmelhh.github.io/good-vibes-to-go/, Supabase project (Frankfurt) with a test mailbox code |
| Production | same GitHub Pages site and Supabase project (lean setup until the workshop); the workshop uses its own mailbox code |
| Release | card by card: merged to `main` after Julia's go = on the site |
| Release extras | before the workshop: reset the test mailbox, create the workshop mailbox |
| Tags | `card-NN` on the merged commit; `workshop-2026-12-15` on the version used in the workshop |
| Agents | none (one chat) |

## Team memory

| | |
|---|---|
| Location | `docs/memory/` in this repo |
| Files | `context.md`, `decisions.md`, `open-questions.md` |
| Lock file | `docs/memory/.lock` |
| Decisions channel | #workshop-widgets (C0CR9NYAPE3) |

## Language

Cards, posts and specs in German. Code in English, commit messages in German.

## Project rules

- Workshop on 15.12.2026: everything needed for it lives in the band "Workshop 15.12."; anything else goes to "Später".
- Letters are never shown in chat, issues or logs; test data only.
- The Supabase publishable key may be in `config.js`; the secret / service_role key never.
