class DailyDigestJob < ApplicationJob
  queue_as :default

  def perform
    User.find_each do |user|
      next if user.teams.none?

      TaskMailer.daily_digest(user).deliver_now
    end
  end
end
to
