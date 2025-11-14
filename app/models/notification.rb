class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :notifiable, polymorphic: true, optional: true

  validates :title, presence: true

  scope :unread, -> { where(read_at: nil) }
  scope :read, -> { where.not(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  # Mark notification as read
  def mark_as_read!
    update(read_at: Time.current) unless read?
  end

  # Mark notification as unread
  def mark_as_unread!
    update(read_at: nil) if read?
  end

  # Check if notification has been read
  def read?
    read_at.present?
  end

  # Class method to mark multiple notifications as read
  def self.mark_all_as_read
    unread.update_all(read_at: Time.current)
  end
end
