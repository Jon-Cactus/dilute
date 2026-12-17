# Dilute

Dilute is an app for writing perfume formulas. You enter each ingredient, how diluted it is and how many grams you added, and it calculates the raw weights, the percentages and the final concentration. It replaces a Google Sheet.

## How It Works

1. **Create a perfume.** Each perfume has four sections: accords, base notes, mid notes and top notes. Perfumes can be organized in folders.
2. **Fill in the sheet.** Choose an ingredient or type a new one. Every change is saved and all the numbers are updated.
3. **Build accords.** An accord is a mix with its own formula. Add it to a perfume and its dilution is already filled in.
4. **Make versions.** Copy a formula into a new version for the next trial. The versions are tabs at the bottom of the page.
5. **Check the limits.** Ingredients over their IFRA safety limit are highlighted, even when they are inside an accord.

## Getting Started

You need Ruby 3.3.5, PostgreSQL and Node.js (only to compile the stylesheets).

```
bundle install
rails db:create
rails db:migrate
rails db:seed
rails server
```

The seeds create the shared catalogue of ingredients from `db/seeds/ingredients.yml`.

## The Models

| Model | What it is |
| --- | --- |
| `User` | Has perfumes, accords, folders and their own ingredients |
| `Folder` | Groups perfumes |
| `Perfume` and `Accord` | A name and a list of versions |
| `Version` | One version of a perfume **or** an accord. It has the formula, the notes and the result |
| `FormulaItem` | One row of a formula: an ingredient **or** an accord version, with its dilution and weight |
| `Ingredient` | Without a user it's in the shared catalogue, with a user only they can see it |

A perfume uses a *version* of an accord, not the accord itself. That way a new version of an accord doesn't change the old formulas.

## What Happens When You Type a Weight

1. The input calls `updateItem` in `formula_controller.js` (Stimulus), which sends the change with `fetch`.
2. `FormulaItemsController#update` finds the row, checks that it belongs to the current user and saves it.
3. One change modifies the percentages of every row, so the action renders `versions/results.json.jbuilder` with all the results. They are calculated in `version.rb` and `formula_item.rb`.
4. `formula_controller.js` puts the new numbers in their cells.

Adding a row doesn't need custom JavaScript: it's a Turbo Stream (`formula_items/create.turbo_stream.erb`).

## The IFRA Limits

IFRA publishes the maximum percentage of some ingredients in a finished perfume. The catalogue has the limits of the 51st Amendment for fine fragrance (category 4). `db/seeds/ingredients.yml` says where the numbers come from. They are a guide, not a safety certificate.

## Tests

```
rails test
rails test:system
```

The system tests need Chrome. One of them checks that the app gives the same results as the original Google Sheet.
