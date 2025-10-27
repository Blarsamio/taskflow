class Current < ActiveSupport::CurrentAttributes
  attribute :session
  attribute :user
  attribute :team

  def user
    super
    self.session = nil unless user
  end
end
