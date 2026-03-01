class Schedule < ApplicationRecord
  belongs_to :tenant

  enum schedule_type: { dine_in: 0, takeaway: 1, delivery: 2 }
  enum day_of_week: { monday: 0, tuesday: 1, wednesday: 2, thursday: 3, friday: 4, saturday: 5, sunday: 6 }
end
