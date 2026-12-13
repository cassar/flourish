require 'test_helper'

class CloseDueDistributionsJobTest < ActiveJob::TestCase
  test 'closes distributions whose claim window has passed, and only those' do
    due = gardens(:general).distributions.create!(number: 10, amount_in_base_units: 1_000)
    not_yet = gardens(:general).distributions.create!(number: 11, amount_in_base_units: 1_000)

    travel_to due.closes_at + 1.minute do
      not_yet.update!(closes_at: 1.hour.from_now)
      CloseDueDistributionsJob.perform_now
    end

    assert_not due.reload.open?
    assert_predicate not_yet.reload, :open?
  end
end
