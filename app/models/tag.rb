class Tag < ApplicationRecord
  has_many :task_tags, dependent: :destroy
  has_many :tasks, through: :task_tags

  validates :name, presence: true, uniqueness: true

  before_update :prevent_system_tag_modification
  before_destroy :prevent_system_tag_modification

  private

  def prevent_system_tag_modification
    return unless is_system?

    errors.add(:base, 'System tags cannot be modified or deleted')
    throw(:abort)
  end
end
