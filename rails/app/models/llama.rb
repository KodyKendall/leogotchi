class Llama < ApplicationRecord
  belongs_to :user
  has_many :activities, dependent: :destroy

  validates :name, presence: true
  validates :hunger, :happiness, :energy, :cleanliness, inclusion: { in: 0..100 }
  
  before_create :set_default_stats

  # Apply stat decay based on time elapsed since last update
  def apply_stat_decay!
    return unless is_alive

    # Calculate minutes since last update
    minutes_elapsed = ((Time.current - (last_action_at || created_at)) / 60).to_i
    return if minutes_elapsed < 1 # Only decay if at least 1 minute has passed

    # Decay rates per minute
    decay_hunger = minutes_elapsed * 2      # Hunger increases (gets hungrier)
    decay_happiness = minutes_elapsed * 1   # Happiness decreases
    decay_energy = minutes_elapsed * 1      # Energy decreases
    decay_cleanliness = minutes_elapsed * 1 # Cleanliness decreases

    new_hunger = [hunger + decay_hunger, 100].min
    new_happiness = [happiness - decay_happiness, 0].max
    new_energy = [energy - decay_energy, 0].max
    new_cleanliness = [cleanliness - decay_cleanliness, 0].max

    update(
      hunger: new_hunger,
      happiness: new_happiness,
      energy: new_energy,
      cleanliness: new_cleanliness,
      last_action_at: Time.current
    )
  end

  private

  def set_default_stats
    self.hunger = 50
    self.happiness = 80
    self.energy = 80
    self.cleanliness = 70
    self.is_alive = true
    self.last_action_at = Time.current
  end
end
