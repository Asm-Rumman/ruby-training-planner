# frozen_string_literal: true

require_relative 'test_helper'

class TestStore < Minitest::Test
  include TestHelpers
  include TrainingPlanner

  def test_ids_increment
    store = Store.new(tmp_path)
    assert_equal 'P1', store.add_participant(name: 'A').id
    assert_equal 'P2', store.add_participant(name: 'B').id
    assert_equal 'S1', store.add_session(title: 'X', date: '2027-02-01', start_time: '09:00', end_time: '10:00').id
  end

  def test_save_and_reload
    store = Store.new(tmp_path)
    store.add_participant(name: 'Rima', organization: 'NGO')
    s = store.add_session(title: 'Safety', date: '2027-02-01', start_time: '09:00', end_time: '10:00')
    store.enroll('P1', s.id)
    store.save

    again = Store.new(tmp_path)
    assert_equal 'Rima', again.participant('P1').name
    assert_equal ['P1'], again.session('S1').enrolled
  end

  def test_unknown_ids_raise
    store = Store.new(tmp_path)
    assert_raises(Error) { store.participant('P9') }
    assert_raises(Error) { store.session('S9') }
  end

  def test_enroll_blocked_by_clash
    store = Store.new(tmp_path)
    store.add_participant(name: 'A')
    store.add_session(title: 'One', date: '2027-02-01', start_time: '09:00', end_time: '11:00')
    store.add_session(title: 'Two', date: '2027-02-01', start_time: '10:00', end_time: '12:00')
    store.enroll('P1', 'S1')
    err = assert_raises(Error) { store.enroll('P1', 'S2') }
    assert_match(/already has S1/, err.message)
  end

  def test_corrupt_file_gives_friendly_error
    File.write(tmp_path, '{ not json')
    err = assert_raises(Error) { Store.new(tmp_path) }
    assert_match(/not valid JSON/, err.message)
  end

  def test_sample_data_loads
    sample = File.expand_path('../data/sample.json', __dir__)
    store = Store.new(sample)
    assert_operator store.sessions.size, :>=, 3
    assert_operator store.participants.size, :>=, 4
  end
end
