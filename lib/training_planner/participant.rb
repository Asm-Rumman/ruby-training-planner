# frozen_string_literal: true

module TrainingPlanner
  # A person who can be enrolled in sessions.
  class Participant
    attr_reader :id, :name, :organization

    def initialize(id:, name:, organization: '')
      name = name.to_s.strip
      raise Error, 'participant name cannot be empty' if name.empty?

      @id = id
      @name = name
      @organization = organization.to_s.strip
    end

    def to_h
      { 'id' => id, 'name' => name, 'organization' => organization }
    end

    def self.from_h(hash)
      new(id: hash.fetch('id'), name: hash.fetch('name'), organization: hash['organization'] || '')
    end
  end
end
