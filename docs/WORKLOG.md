# Work log

How Dilute is being built, and by whom: Jonathan, working with Claude (Claude Code). Newest session first.

Each session records what was asked for, what **Jonathan** did on their own, what **Claude** did, the decisions behind
it, and what is still open. Jonathan's own changes are found by comparing the repository with where the last session
left it (its "Left at" line), so they are listed even when nobody mentioned them.

## Open questions

- **IFRA 52nd Amendment.** Expected January 2027. The limits in `db/seeds/ingredients.yml` will need reviewing.
- **Limits to double-check.** IFRA's site blocks automated downloads, so the limits come from search excerpts of its
  sheets. Bergamot, lemon, eugenol and vetiveryl acetate come from other perfumery sites. Grapefruit, lime, cyclamen
  aldehyde and citronellyl acetate show "Check" because no figure could be confirmed.
- **Ruby 3.3.5.** Brakeman reports a critical vulnerability (CVE-2026-132825) and says to upgrade to 3.3.14 or later.
- **Hosting.** Jonathan wants a link to share. Claude suggested Heroku: upgrade Ruby, use one production database
  instead of four, and add a `Procfile`. Not decided yet.

## 2026-12-21: A beaker icon

### Asked for

- A beaker in `#09bc8a` as the app's icon, on the browser tab and next to "Dilute" in the nav bar.

### Jonathan

- `7293837`: committed the read-only accord dilution from 2026-12-19.

### Claude

- Drew the beaker as an SVG (`public/icon.svg`) and made the 512 px PNG from it (`public/icon.png`). The nav bar shows
  the same SVG.

### Decisions

| Decision | Why |
| --- | --- |
| A spout and liquid, no measuring marks | Of four drafts, it was the only one still clear at 16 px, the size of a browser tab. |
| The PNG is rendered with Chromium | ImageMagick's built-in SVG renderer left out the outline of the glass. |

### Left at

`7293837`, plus the beaker icon, uncommitted.

## 2026-12-19: Accord dilutions can't be typed

### Asked for

- The dilution of an accord in a perfume shouldn't be changeable: it comes from the accord's own formula.
- (2026-12-17) An explanation of the error when making a new version, so Jonathan could fix it on their own.

### Jonathan

- `2ec4359` "App functional": committed all of Claude's work from the first two sessions, and pushed it to GitHub.
- `a1a751b`: wrapped `Version#copy` in a transaction with `save!`, so a failed copy saves nothing. Claude gave the
  code to paste. The comment above `copy` was pasted twice (rubocop flags it).

### Claude

- Explained the error: the development server was started before the versions migration and still had the old
  columns of `formula_items`. Restarting it fixed the error; the transaction stops a failed copy leaving an empty
  version.
- Accord rows show the accord's dilution read-only, and the model refuses a typed one.

### Decisions

| Decision | Why |
| --- | --- |
| An accord row always uses the accord's dilution | Replaces "typing a dilution overrides it" from 2026-12-17. The dilution is a result of the accord's formula. |
| Read-only inputs instead of text cells | The row keeps the same layout and the JavaScript that fills in the numbers doesn't change. |

### Left at

`a1a751b`, plus the read-only accord dilution, uncommitted.

## 2026-12-17: Versions, and code in Jonathan's style

### Asked for

- Versions of a formula, as tabs at the bottom of the page.
- All the code rewritten so a strong Le Wagon graduate would write it and could explain it in an interview. The style
  comes from Jonathan's own projects: `rails-wikinimous`, `rails-watch-list`, `rails-task-manager`, `rails-yelp-mvp`,
  `rails-longest-word-game`, their commits in `reel-trips`, and the latest `fullstack-challenges`. Not from `taolao`.
- The sheet's "Formula (1000)" and "Drops" columns aren't needed for now.

### Jonathan

- Signed up in the development app and started a first perfume. No code changes or commits since the last session.

### Claude

- **Versions:** a new `Version` model has the formula, date, description, notes and result. Perfumes and accords have
  many versions. Jonathan's perfume became a V1. Versions can be copied, renamed and deleted.
- **Simpler code:** the calculations moved from JavaScript to the Ruby models. Custom JavaScript was replaced by a
  datalist (ingredient names), a select (accords) and a Turbo Stream (new rows).
- **Tests:** rewritten for the new structure, including the one against the Google Sheet.

### Decisions

| Decision | Why |
| --- | --- |
| A version has an optional `perfume` and an optional `accord` | Easier to explain than a polymorphic association, and it allows real foreign keys. |
| A perfume row uses a version of an accord | A new accord version doesn't change old formulas. Editing the version in use still does, and its page says so. |
| The result and the mixed checks aren't copied to a new version | They belong to the trial that was made. |
| All the maths is in Ruby | It was partly written twice. Now there is one place to read, test and explain. |
| Numbers update when you leave a field, not while typing | The cost of calculating on the server. Google Sheets does the same. |
| New migrations instead of editing the old ones | The old ones had already run on a database with data. |

### Left out to keep it simple

Moving rows with the arrow keys, retrying automatically when the connection is lost (there is a message instead), and
the highest amount of each accord that the IFRA limits allow (an accord over a limit says "Over").

### Left at

`e23f863`, plus all of Claude's work from both sessions, uncommitted.

## 2026-12-17: First version of the app

### Asked for

Perfume sheets modelled on Jonathan's Google Sheet, organized in folders: accords, base, mid and top sections with
three starting rows each, draggable rows, calculated weights and percentages, a mixed checkbox and comments. Accords
with their own sheets, their dilution filled in when used, and their contents shown on hover. IFRA limits if possible.
A dark, modern look built on five given colors. Partway through: this log.

### Jonathan

- Designed the first table structure (user, perfume, formula, accord, ingredient) and supplied the Google Sheet whose
  layout and arithmetic the app follows.
- `317e2b1` Created the Rails app from Le Wagon's Devise template.
- `e23f863` "init project": added the Perfume, Formula, Accord and Ingredient models, their migrations and empty tests.
  Committed while Claude was already working, so Claude's changes start from here.

### Claude

- **Data:** reworked those models and migrations, which hadn't been run yet. Added folders, usernames and a seeded
  catalogue of 141 ingredients.
- **Sheet:** one sheet shared by perfumes and accords. It calculates while typing and saves by itself.
- **Pages:** perfumes by folder, accords, ingredients, home and the account forms, all restyled.
- **Tests:** models, controllers and the sheet in a real browser. One test enters every row visible in the Google Sheet
  screenshot and checks for the same percentages.

### Decisions

| Decision | Why |
| --- | --- |
| `Formula` became `FormulaItem`, one row of a sheet, shared by perfumes and accords | The original table already held one ingredient or accord per row. |
| Perfumes and accords point to their user, not the other way round | `user.perfume_id` would allow only one perfume each. |
| Ingredient names are both suggested and free text | Jonathan was unsure which to use. New names are saved to the user's own ingredients. |
| An accord row follows the accord's current dilution | It stays right when the accord changes. Typing a dilution overrides it; clearing it goes back. |
| Accords go only in the accords section, and can't contain other accords | Matches the request and the original tables. |
| IFRA totals add up a material across rows and inside accords | The limits apply to the finished product, not to each row. |
| Limits that couldn't be confirmed show "Check" | A guessed safety limit is worse than none. |
| The sheet's per-1000 formula columns and drops column were left out | They weren't in the list of fields asked for. |

### Left at

`e23f863`, plus all of Claude's work above, uncommitted.
