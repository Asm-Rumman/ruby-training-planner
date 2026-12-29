# frozen_string_literal: true

require 'minitest/autorun'
require 'tmpdir'
require 'stringio'
require_relative '../lib/training_planner'

# Shared helpers: a throw-away data file path and a way to run the CLI capturing output.
module TestHelpers
  def tmp_path
    @tmp_dir ||= Dir.mktmpdir('trainplan')
    File.join(@tmp_dir, 'data.json')
  end

  def teardown
    FileUtils.remove_entry(@tmp_dir) if @tmp_dir && Dir.exist?(@tmp_dir)
  end

  def run_cli(*args)
    out = StringIO.new
    err = StringIO.new
    status = TrainingPlanner::CLI.new(['--data', tmp_path, *args], out: out, err: err, env: {}).run
    [status, out.string, err.string]
  end
end
