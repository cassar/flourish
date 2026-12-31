# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Development
bin/dev                          # Full dev stack (Rails + JS + CSS watchers)

# Testing
bin/ci                           # Run everything Buildkite runs (also runs on git push via lefthook)
bin/rails test                   # Run all tests
bin/rails test test/models/foo_test.rb           # Run single test file
bin/rails test test/models/foo_test.rb:42        # Run specific test at line

# Linting & Security
bundle exec rubocop              # Ruby style (uses Omakase config)
bundle exec brakeman             # Security scan
bundle exec bundler-audit        # Gem vulnerabilities

# Database
bin/rails db:setup               # Create + migrate + seed
bin/rails db:migrate             # Run pending migrations
```

## Worktrees

Work directly on `main` in the main checkout by default. Use a git worktree only when running agents in parallel, so they don't trample each other's working tree.

In a worktree (under `.claude/worktrees/`):

- Run `bin/worktree` once before anything else. It links `config/master.key` and `config/credentials/production.key` from the main checkout, installs dependencies, builds assets, and copies the development database.
- Don't use port 3001 or `flourish.test`; those belong to the main checkout's server. Pick a free port outside 3001–3005, which the other apps' main checkouts use (e.g. `PORT=3011`), and use `http://localhost:<port>`.
- When done, rebase onto `origin/main` and push straight to `main` (no PRs), then remove the worktree and its branch.

## Production infrastructure

The app runs as a Docker container on a home server, managed by Kamal.

**This box also runs 4 other apps (focus_machine, skrol, bean_counter, cassar_constructions) plus Buildkite CI, all on the same 12 cores / ~24GB RAM.** Before changing memory limits, deploy/CI concurrency, or anything else that affects capacity, read `~/GitHub/cassar_code_infrastructure/CLAUDE.md` — changes scoped to this repo alone can still starve or crash the others.

**SSH access:**
```bash
ssh -i ~/.ssh/home-server ubuntu@100.115.240.52
# or, with the SSH config alias set up on the Mac:
ssh home-server
```

**Interact with the running app** (from this repo directory). Use `bin/kamal`, not bare `kamal` — Rails comes from git here, so kamal's activesupport dependency is only visible through Bundler; bare `kamal` breaks whenever the active Ruby has no released activesupport gem installed (e.g. right after a Ruby bump):
```bash
bin/kamal console  # Rails console
bin/kamal shell    # bash inside the container
bin/kamal logs     # tail logs
bin/kamal dbc      # database console
```

**Logs** (CloudWatch, via the default AWS profile):
```bash
aws logs tail /flourish/production --follow
```

**Deploy** (Buildkite triggers automatically on pushes to `main`; to deploy manually):
```bash
bin/kamal deploy
```

## Observability & CI queries

**CI status** (Buildkite org `cassar-code-constructions`, pipeline `flourish` — pipeline slugs are hyphenated and don't always match the repo name; `bk` is pre-configured on the Mac):
```bash
bk build list --pipeline flourish                   # recent builds
bk build view <build-number> --pipeline flourish    # one build's steps/logs
bk agent list                                       # is home-1..home-6 online/busy right now
```

**Performance** (request, query and job timings) is recorded by Rails Pulse in its own SQLite database. Its dashboard is switched off because anyone can sign up; read it through the API at `/rails_pulse/api/v1`, using the `rails_pulse_api_token` credential in an `X-Rails-Pulse-Token` header.

**Errors** are reported to Cassar Constructions: `config/initializers/cassar_errors.rb` posts every production `Rails.error` report (unhandled request and job errors, plus explicit `Rails.error.report` calls) to the "Flourish Exceptions" inbox at https://cassarconstructions.com/inboxes. The inbox URL is the `cassar_errors_url` credential. Repeats of the same error are grouped into one message with an occurrence count. Recent errors:
```bash
cd ~/GitHub/cassar_constructions && bin/kamal app exec --reuse 'bin/rails runner "Inbox.find_by!(name: %q(Flourish Exceptions)).messages.order(updated_at: :desc).limit(10).each { |m| puts [m.occurrences, m.payload[%q(error_class)], m.payload[%q(message)]].join(%q( | )) }"'
```

Domain: flourish.buzz
