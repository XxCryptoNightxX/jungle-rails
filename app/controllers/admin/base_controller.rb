module Admin
  class BaseController < ApplicationController
    before_action :require_admin

    private

    def require_admin
      redirect_to root_path, alert: "Administrator access is required." unless current_user&.admin?
    end
  end
end
