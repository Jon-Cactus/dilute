module ApplicationHelper
  # 0.25 => "0.250"
  def grams(number)
    number_with_precision(number, precision: 3)
  end

  # 5.8 => "5.80%"
  def percent(number)
    number_to_percentage(number, precision: 2)
  end

  # 10.0000 => "10" and 0.0430 => "0.043"
  def without_zeros(number, precision = 4)
    number_with_precision(number, precision: precision, strip_insignificant_zeros: true)
  end
end
