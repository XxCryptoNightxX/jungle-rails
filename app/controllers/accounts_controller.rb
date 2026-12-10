class AccountsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: [:email, :password]))
    if @user.save
      start_session(@user)
      redirect_to root_path, notice: "Account created."
    else
      render :new, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:email, "has already been taken")
    render :new, status: :unprocessable_content
  end
end
