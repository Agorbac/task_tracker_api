class TaskInstance < ApplicationRecord
  belongs_to :task

  validates :date, presence: true

  enum :status, {
    pending: 0,
    done: 1,
    cancelled: 2
  }
end
