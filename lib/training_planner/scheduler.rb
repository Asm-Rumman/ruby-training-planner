# frozen_string_literal: true

module TrainingPlanner
  # Detects overlapping sessions.
  module Scheduler
    module_function

    # True when two sessions share a date and their time ranges overlap.
    # Back-to-back sessions (one ends exactly when the next starts) do NOT overlap.
    def overlap?(a, b)
      return false unless a.date == b.date

      a.start_minute < b.end_minute && b.start_minute < a.end_minute
    end

    # The first other session the participant is already enrolled in that overlaps +target+, or nil.
    def clash_for(participant_id, target, all_sessions)
      all_sessions.find do |other|
        other.id != target.id && other.enrolled.include?(participant_id) && overlap?(other, target)
      end
    end

    # Every pair of sessions that overlap AND use the same non-empty venue (a room double-booking).
    def venue_conflicts(all_sessions)
      pairs = []
      all_sessions.combination(2) do |a, b|
        next if a.venue.empty? || a.venue.casecmp(b.venue) != 0

        pairs << [a, b] if overlap?(a, b)
      end
      pairs
    end
  end
end
