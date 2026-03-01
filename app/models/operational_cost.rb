class OperationalCost < ApplicationRecord
  belongs_to :tenant

  enum category: {
    rent: 0,
    utilities: 1,
    salaries: 2,
    supplies: 3,
    maintenance: 4,
    marketing: 5,
    insurance: 6,
    taxes: 7,
    other_cost: 8
  }, _prefix: true

  enum recurrence: { one_time: 0, daily: 1, weekly: 2, monthly: 3, yearly: 4 }

  validates :amount, numericality: { greater_than: 0 }
end
