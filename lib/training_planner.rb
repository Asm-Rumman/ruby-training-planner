# frozen_string_literal: true

# Training Planner: plan training sessions, enroll participants,
# detect scheduling clashes and produce attendance reports.
module TrainingPlanner
  VERSION = '1.0.0'

  # Raised for any user-correctable problem (bad input, unknown id, full session...).
  class Error < StandardError; end
end

require_relative 'training_planner/participant'
require_relative 'training_planner/session'
require_relative 'training_planner/store'
require_relative 'training_planner/scheduler'
require_relative 'training_planner/reports'
require_relative 'training_planner/cli'
