# frozen_string_literal: true

require_relative 'test_helper'

class TestCLI < Minitest::Test
  include TestHelpers

  def test_full_workflow
    assert_equal 0, run_cli('add-participant', 'Rima Akter', 'Field Team').first
    assert_equal 0, run_cli('add-session', 'First aid', '2027-04-01', '09:00', '12:00',
                            '--venue', 'Hall', '--capacity', '3').first
    status, out, = run_cli('enroll', 'P1', 'S1')
    assert_equal 0, status
    assert_match(/2 seats left/, out)
    assert_equal 0, run_cli('attend', 'P1', 'S1').first

    _, report, = run_cli('report')
    assert_includes report, '100%'
    _, schedule, = run_cli('schedule')
    assert_match(/First aid @ Hall/, schedule)
  end

  def test_user_error_returns_1_and_message
    status, _, err = run_cli('enroll', 'P1', 'S1')
    assert_equal 1, status
    assert_match(/unknown participant/, err)
  end

  def test_bad_date_reported
    status, _, err = run_cli('add-session', 'X', '2027-13-01', '09:00', '10:00')
    assert_equal 1, status
    assert_match(/invalid date/, err)
  end

  def test_unknown_command_returns_2
    status, _, err = run_cli('explode')
    assert_equal 2, status
    assert_match(/Unknown command/, err)
  end

  def test_help_and_version
    assert_match(/Usage: trainplan/, run_cli('help')[1])
    assert_match(/trainplan #{TrainingPlanner::VERSION}/, run_cli('version')[1])
  end

  def test_conflicts_command
    run_cli('add-session', 'A', '2027-04-01', '09:00', '11:00', '--venue', 'Hall')
    run_cli('add-session', 'B', '2027-04-01', '10:00', '12:00', '--venue', 'Hall')
    status, out, = run_cli('conflicts')
    assert_equal 0, status
    assert_match(/CONFLICT at Hall: S1/, out)
  end

  def test_no_conflicts_message
    assert_match(/No venue conflicts/, run_cli('conflicts')[1])
  end

  def test_csv_report_flag
    run_cli('add-participant', 'Karim')
    run_cli('add-session', 'A', '2027-04-01', '09:00', '11:00')
    run_cli('enroll', 'P1', 'S1')
    assert_match(/^session_id,/, run_cli('report', '--csv')[1])
  end

  def test_missing_data_value
    status, _, err = TrainingPlanner::CLI.new(['--data'], out: StringIO.new, err: StringIO.new, env: {}).run
    assert_equal 1, status
  end
end
