module ApplicationHelper
  def cad(cents)
    number_to_currency(cents / 100.0, unit: "$", precision: 2) + " CAD"
  end
end
