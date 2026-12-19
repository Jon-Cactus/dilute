module VersionsHelper
  # The calculated cells for one row, for a whole section, or for an accord's card.
  # The sheet uses this when the page loads, and versions/results.json.jbuilder uses it after each change.
  def calculated_cells(version, items)
    weight = items.sum(&:grams)
    raw_weight = items.sum(&:raw_weight)

    {
      raw_weight: number_with_precision(raw_weight, precision: 4),
      weight: grams(weight),
      raw_in_finished: percent(version.percentage_of_total(raw_weight)),
      raw_in_concentrate: percent(version.percentage_of_concentrate(raw_weight)),
      in_total: percent(version.percentage_of_total(weight))
    }
  end

  # The text of the "Max allowed" column
  def max_allowed(item)
    if item.accord_version
      item.over_limit? ? "Over" : "–"
    elsif item.ingredient
      ifra_limit(item.ingredient)
    else
      "–"
    end
  end

  # "Check" means that IFRA has a limit for this ingredient, but we don't know the number
  def ifra_limit(ingredient)
    if ingredient.ifra_limit
      "#{without_zeros(ingredient.ifra_limit)}%"
    elsif ingredient.ifra_note.present?
      "Check"
    else
      "–"
    end
  end

  # The dilution of an accord is calculated, so we round it to two decimals
  def dilution_field(item)
    item.accord_row? ? without_zeros(item.current_dilution, 2) : without_zeros(item.dilution)
  end

  def alcohol_field(item)
    item.accord_row? ? without_zeros(item.alcohol, 2) : without_zeros(item.alcohol)
  end

  # The options of the accord select: every version of every accord of the user
  def accord_options
    versions = current_user.accord_versions.includes(:accord)
    versions.map { |version| [version.full_name, version.id] }.sort
  end
end
