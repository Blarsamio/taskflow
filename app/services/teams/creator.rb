module Teams
  class Creator
    def initialize(team_params:, creator:)
      @team_params = team_params
      @creator = creator
    end

    def call
      ActiveRecord::Base.transaction do
        @team = Team.new(@team_params)
        @team.save!
        @team.memberships.create!(user: @creator, role: "admin")
      end
      true
    rescue
      false
    end
  end
  attr_reader :team
end
