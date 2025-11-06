class DecayLlamaStatsJob < ApplicationJob
  queue_as :default

  def perform
    # Decay stats for all alive llamas
    Llama.where(is_alive: true).find_each do |llama|
      # Hunger increases (gets hungrier) every minute
      new_hunger = [llama.hunger + 2, 100].min

      # Happiness decreases if not played with (slowly)
      new_happiness = [llama.happiness - 1, 0].max

      # Energy decreases while awake (slowly)
      new_energy = [llama.energy - 1, 0].max

      # Cleanliness decreases over time (slowly)
      new_cleanliness = [llama.cleanliness - 1, 0].max

      llama.update(
        hunger: new_hunger,
        happiness: new_happiness,
        energy: new_energy,
        cleanliness: new_cleanliness
      )
    end
  end
end
