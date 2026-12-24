# ayanich.github.io: project rules

My public CV site: plain HTML, no build step. `index.html` is the whole site and `404.html` the
not-found page. The README says what each section holds.

## Check

`bash scripts/check.sh` must pass before a change is done: HTML validity, anchors, and the workflow
policy. After changing an external link, also run `./scripts/check-links.sh`.

## A merge is a deploy

GitHub Pages serves `main` as it is, with no staging. So merging is my step, never Claude's.
Everything in the repo is public, this file included.

- **Never invent or improve a fact about me.** Employers, titles, dates, numbers and skills come
  from me. If one is missing or looks wrong, ask, or say so in the PR.
- **Never add personal details that aren't on the page already,** or anything internal to an
  employer or client.
- **Keep it plain HTML:** no build step, framework, tracker or new third-party script unless I ask.
- **Keep the job names in `.github/workflows/`.** They're required checks, so a renamed job blocks
  every merge.
- **Never edit `.github/dependabot.yml`.** `github-terraform-ayanich` manages it.
