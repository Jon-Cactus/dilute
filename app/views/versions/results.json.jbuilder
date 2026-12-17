# All the calculated numbers of the sheet. formula_controller.js puts them on the page after each change.
json.total_weight grams(@version.total_weight)
json.concentrate_weight grams(@version.concentrate_weight)
json.concentration percent(@version.concentration)
json.warnings_html render(partial: "versions/ifra_warnings", formats: :html, locals: { version: @version })

json.sections @version.sections.keys do |section|
  json.name section
  json.cells calculated_cells(@version, @version.items_in(section))
end

json.items @version.formula_items do |item|
  json.id item.id
  json.cells calculated_cells(@version, [item])
  json.dilution dilution_field(item)
  json.alcohol alcohol_field(item)
  json.max_allowed max_allowed(item)
  json.ifra_note item.ingredient&.ifra_note.to_s
  json.over_limit item.over_limit?
end
