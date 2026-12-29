# frozen_string_literal: true

require_relative 'test_helper'

class TestParticipant < Minitest::Test
  include TrainingPlanner

  def test_strips_and_stores_fields
    p = Participant.new(id: 'P1', name: '  Rima Akter ', organization: ' Field Team ')
    assert_equal 'Rima Akter', p.name
    assert_equal 'Field Team', p.organization
  end

  def test_blank_name_rejected
    assert_raises(Error) { Participant.new(id: 'P1', name: '   ') }
  end

  def test_nil_name_rejected
    assert_raises(Error) { Participant.new(id: 'P1', name: nil) }
  end

  def test_round_trip_through_hash
    original = Participant.new(id: 'P2', name: 'Karim', organization: 'Logistics')
    copy = Participant.from_h(original.to_h)
    assert_equal original.to_h, copy.to_h
  end
end
