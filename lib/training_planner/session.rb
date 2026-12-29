# frozen_string_literal: true

require 'date'

module TrainingPlanner
  # One training session on a given day between two clock times.
  class Session
    TIME_FORMAT = /\A([01]\d|2[0-3]):[0-5]\d\z/.freeze

    attr_reader :id, :title, :date, :start_time, :end_time, :venue, :capacity,
                :enrolled, :attended

    def initialize(id:, title:, date:, start_time:, end_time:, venue: '', capacity: 20,
                   enrolled: [], attended: [])
      @id = id
      @title = title.to_s.strip
      raise Error, 'session title cannot be empty' if @title.empty?

      @date = parse_date(date)
      @start_time = check_time(start_time)
      @end_time = check_time(end_time)
      raise Error, 'end time must be after start time' unless minutes(@end_time) > minutes(@start_time)

      @venue = venue.to_s.strip
      @capacity = Integer(capacity)
      raise Error, 'capacity must be at least 1' if @capacity < 1

      @enrolled = enrolled.dup
      @attended = attended.dup
    rescue ArgumentError
      raise Error, 'capacity must be a whole number'
    end

    def start_minute
      minutes(start_time)
    end

    def end_minute
      minutes(end_time)
    end

    def full?
      enrolled.size >= capacity
    end

    def seats_left
      capacity - enrolled.size
    end

    def enroll(participant_id)
      raise Error, "participant #{participant_id} is already enrolled in #{id}" if enrolled.include?(participant_id)
      raise Error, "session #{id} is full (#{capacity} seats)" if full?

      enrolled << participant_id
    end

    def mark_attended(participant_id)
      raise Error, "participant #{participant_id} is not enrolled in #{id}" unless enrolled.include?(participant_id)

      attended << participant_id unless attended.include?(participant_id)
    end

    # Share of enrolled people who attended, as a float 0.0..1.0 (0.0 when nobody is enrolled).
    def attendance_rate
      return 0.0 if enrolled.empty?

      attended.size.to_f / enrolled.size
    end

    def to_h
      {
        'id' => id, 'title' => title, 'date' => date.to_s, 'start_time' => start_time,
        'end_time' => end_time, 'venue' => venue, 'capacity' => capacity,
        'enrolled' => enrolled, 'attended' => attended
      }
    end

    def self.from_h(hash)
      new(id: hash.fetch('id'), title: hash.fetch('title'), date: hash.fetch('date'),
          start_time: hash.fetch('start_time'), end_time: hash.fetch('end_time'),
          venue: hash['venue'] || '', capacity: hash['capacity'] || 20,
          enrolled: hash['enrolled'] || [], attended: hash['attended'] || [])
    end

    private

    def parse_date(value)
      Date.iso8601(value.to_s)
    rescue ArgumentError
      raise Error, "invalid date '#{value}' (use YYYY-MM-DD)"
    end

    def check_time(value)
      value = value.to_s
      raise Error, "invalid time '#{value}' (use HH:MM, 24-hour)" unless value.match?(TIME_FORMAT)

      value
    end

    def minutes(hhmm)
      h, m = hhmm.split(':').map(&:to_i)
      (h * 60) + m
    end
  end
end
