# frozen_string_literal: true

require 'json'
require 'fileutils'

module TrainingPlanner
  # Holds all participants and sessions and persists them to one JSON file.
  class Store
    attr_reader :path, :participants, :sessions

    def initialize(path)
      @path = path
      @participants = {}
      @sessions = {}
      load_file if File.exist?(path)
    end

    def add_participant(name:, organization: '')
      id = next_id('P', participants.keys)
      participants[id] = Participant.new(id: id, name: name, organization: organization)
    end

    def add_session(title:, date:, start_time:, end_time:, venue: '', capacity: 20)
      id = next_id('S', sessions.keys)
      sessions[id] = Session.new(id: id, title: title, date: date, start_time: start_time,
                                 end_time: end_time, venue: venue, capacity: capacity)
    end

    def participant(id)
      participants.fetch(id) { raise Error, "unknown participant '#{id}'" }
    end

    def session(id)
      sessions.fetch(id) { raise Error, "unknown session '#{id}'" }
    end

    # Enrolls a participant. Refuses if the person is already booked in an overlapping session.
    def enroll(participant_id, session_id)
      person = participant(participant_id)
      target = session(session_id)
      clash = Scheduler.clash_for(person.id, target, sessions.values)
      raise Error, "#{person.name} already has #{clash.id} (#{clash.title}) at that time" if clash

      target.enroll(person.id)
    end

    def mark_attended(participant_id, session_id)
      participant(participant_id)
      session(session_id).mark_attended(participant_id)
    end

    def save
      FileUtils.mkdir_p(File.dirname(File.expand_path(path)))
      data = {
        'participants' => participants.values.map(&:to_h),
        'sessions' => sessions.values.map(&:to_h)
      }
      File.write(path, JSON.pretty_generate(data) + "\n")
    end

    private

    def load_file
      raw = JSON.parse(File.read(path))
      raw.fetch('participants', []).each { |h| participants[h['id']] = Participant.from_h(h) }
      raw.fetch('sessions', []).each { |h| sessions[h['id']] = Session.from_h(h) }
    rescue JSON::ParserError => e
      raise Error, "data file #{path} is not valid JSON: #{e.message}"
    end

    # Next id like P1, P2 ... one higher than the largest existing number.
    def next_id(prefix, existing)
      highest = existing.map { |id| id[1..].to_i }.max || 0
      "#{prefix}#{highest + 1}"
    end
  end
end
