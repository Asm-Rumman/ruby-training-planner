# frozen_string_literal: true

require_relative 'test_helper'

class TestScheduler < Minitest::Test
  include TrainingPlanner

  def sess(id, date, from, to, venue = '')
    Session.new(id: id, title: "T#{id}", date: date, start_time: from, end_time: to, venue: venue)
  end

  def test_overlap_same_day
    assert Scheduler.overlap?(sess('S1', '2027-01-10', '09:00', '11:00'),
                              sess('S2', '2027-01-10', '10:30', '12:00'))
  end

  def test_back_to_back_is_not_overlap
    refute Scheduler.overlap?(sess('S1', '2027-01-10', '09:00', '11:00'),
                              sess('S2', '2027-01-10', '11:00', '12:00'))
  end

  def test_different_days_never_overlap
    refute Scheduler.overlap?(sess('S1', '2027-01-10', '09:00', '11:00'),
                              sess('S2', '2027-01-11', '09:00', '11:00'))
  end

  def test_contained_session_overlaps
    assert Scheduler.overlap?(sess('S1', '2027-01-10', '09:00', '17:00'),
                              sess('S2', '2027-01-10', '12:00', '13:00'))
  end

  def test_clash_for_finds_enrolled_overlap
    a = sess('S1', '2027-01-10', '09:00', '11:00')
    b = sess('S2', '2027-01-10', '10:00', '12:00')
    a.enroll('P1')
    assert_equal a, Scheduler.clash_for('P1', b, [a, b])
    assert_nil Scheduler.clash_for('P2', b, [a, b])
  end

  def test_venue_conflicts_only_same_room
    a = sess('S1', '2027-01-10', '09:00', '11:00', 'Hall')
    b = sess('S2', '2027-01-10', '10:00', '12:00', 'hall')
    c = sess('S3', '2027-01-10', '10:00', '12:00', 'Annex')
    d = sess('S4', '2027-01-10', '10:00', '12:00', '')
    pairs = Scheduler.venue_conflicts([a, b, c, d])
    assert_equal [[a, b]], pairs
  end
end
