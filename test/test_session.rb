# frozen_string_literal: true

require_relative 'test_helper'

class TestSession < Minitest::Test
  include TrainingPlanner

  def build(**over)
    Session.new(**{ id: 'S1', title: 'First aid', date: '2027-01-10', start_time: '09:00',
                    end_time: '11:30', venue: 'Room A', capacity: 2 }.merge(over))
  end

  def test_valid_session
    s = build
    assert_equal Date.new(2027, 1, 10), s.date
    assert_equal 540, s.start_minute
    assert_equal 690, s.end_minute
  end

  def test_bad_date_rejected
    assert_raises(Error) { build(date: '10/01/2027') }
    assert_raises(Error) { build(date: '2027-02-30') }
  end

  def test_bad_time_rejected
    assert_raises(Error) { build(start_time: '9:00') }
    assert_raises(Error) { build(end_time: '24:30') }
    assert_raises(Error) { build(end_time: 'noon') }
  end

  def test_end_must_be_after_start
    assert_raises(Error) { build(start_time: '10:00', end_time: '10:00') }
    assert_raises(Error) { build(start_time: '10:00', end_time: '09:00') }
  end

  def test_capacity_validation
    assert_raises(Error) { build(capacity: 0) }
    assert_raises(Error) { build(capacity: 'many') }
  end

  def test_enroll_until_full
    s = build
    s.enroll('P1')
    s.enroll('P2')
    assert s.full?
    err = assert_raises(Error) { s.enroll('P3') }
    assert_match(/full/, err.message)
  end

  def test_double_enrol_rejected
    s = build
    s.enroll('P1')
    assert_raises(Error) { s.enroll('P1') }
  end

  def test_attendance_requires_enrolment
    s = build
    assert_raises(Error) { s.mark_attended('P9') }
  end

  def test_attendance_rate
    s = build
    assert_equal 0.0, s.attendance_rate
    s.enroll('P1')
    s.enroll('P2')
    s.mark_attended('P1')
    s.mark_attended('P1') # duplicate is ignored
    assert_in_delta 0.5, s.attendance_rate
    assert_equal 1, s.attended.size
  end

  def test_round_trip_through_hash
    s = build
    s.enroll('P1')
    copy = Session.from_h(s.to_h)
    assert_equal s.to_h, copy.to_h
  end
end
