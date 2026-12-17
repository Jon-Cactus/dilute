# Dilute

Perfume formulation app (Rails 8, Hotwire, PostgreSQL). See README.md for setup, structure and tests.

## Coding style

This is a portfolio project that Jonathan has to explain in interviews. Write code that a strong, recent Le Wagon
graduate would write: simple and explicit, but not sloppy. Take the style from Jonathan's own code, in the folder above:
`rails-watch-list`, `rails-yelp-mvp`, `rails-task-manager`, `rails-longest-word-game`, `rails-wikinimous`, the newest
files in `fullstack-challenges`, and their own commits in `reel-trips` (check with `git blame`). Not from `taolao`.

- **Controllers:** find the record inside each action with `current_user.perfumes.find(params[:id])`, then `if save` /
  `else`. Path helpers with the record: `perfume_path(@perfume)`.
- **Models:** associations, validations, then small methods. No concerns, no polymorphic associations, no lambdas.
- **Views:** Bootstrap utility classes, `simple_form_for`, partials with named locals.
- **JavaScript:** small Stimulus controllers, semicolons, double quotes, `innerText`, `const response = await fetch(...)`.
- **SCSS:** flat selectors in px, one file per component.
- **Comments:** short, about why. Prefer what Rails, Turbo or the browser already do over custom code.

## Work log

Jonathan wants a running record of how this app gets built, in `docs/WORKLOG.md`. Keep it up to date without being asked.

- **Starting work:** read the latest entry, then run `git log` and `git status` and compare them with its "Left at"
  line. Anything new that Claude didn't do is Jonathan's: list it under "Jonathan" in the new entry, with commit hashes
  where there are any. Commits by Claude carry a `Co-Authored-By: Claude` trailer.
- **During work:** if files change that you didn't touch, note those as Jonathan's too.
- **Finishing work:** add to the day's entry, or start a new one at the top, with the same headings. Record decisions
  with their reasons, update "Open questions", and rewrite "Left at".
- If it isn't clear who made a change, ask instead of guessing.
- Keep it short: what changed and why, not a list of files.
