# Closes every distribution whose claim window has passed, issuing dividends
# to the members who claimed. Runs on a schedule (config/recurring.yml).
class CloseDueDistributionsJob < ApplicationJob
  queue_as :default

  def perform
    Distribution.due.find_each(&:close!)
  end
end
