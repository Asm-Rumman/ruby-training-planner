# frozen_string_literal: true

require_relative 'test_helper'

class TestReports < Minitest::Test
  include TestHelpers
  include TrainingPlanner

  def populated
    store = Store.new(tmp_path)
    store.add_participant(name: 'Rima Akter', organization: 'Field, North')
    store.add_participant(name: 'Karim')
    store.add_session(title: 'First aid', date: '2027-03-02', start_time: '09:00', end_time: '12:00',
                      venue: 'Hall', capacity: 5)
    store.add_session(title: 'Data safety', date: '2027-03-01', start_time: '14:00', end_time: '16:00')
    store.enroll('P1', 'S1')
    store.enroll('P2', 'S1')
    store.mark_attended('P1', 'S1')
    store
  end

  def test_schedule_sorted_by_date
    lines = Reports.schedule(populated).lines
    assert_match(/S2/, lines.first)
    assert_match(/S1.*@ Hall.*\[2\/5\]/, lines.last)
  end

  def test_empty_messages
    store = Store.new(tmp_path)
    assert_equal "No sessions yet.\n", Reports.schedule(store)
    assert_equal "No participants yet.\n", Reports.participants(store)
  end

  def test_attendance_markdown
    md = Reports.attendance_markdown(populated)
    assert_includes md, '| S1 First aid | 2027-03-02 | 2/5 | 1 | 50% |'
    assert_includes md, 'Overall attendance: 50%'
  end

  def test_overall_rate_zero_when_nobody_enrolled
    assert_equal 0.0, Reports.overall_rate(Store.new(tmp_path))
  end

  def test_csv_quotes_commas
    csv = Reports.roster_csv(populated)
    assert_includes csv, '"Field, North"'
    assert_includes csv, 'P1,Rima Akter,"Field, North",yes'
    assert_includes csv, 'P2,Karim,,no'
  end

  def test_csv_cell_escapes_quotes
    assert_equal '"say ""hi"""', Reports.csv_cell('say "hi"')
  end
end
