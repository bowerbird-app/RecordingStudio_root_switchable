# frozen_string_literal: true

class PublishedPagesController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    render plain: "published"
  end

  def missing
    head :not_found
  end

  def bounce
    redirect_to published_path
  end
end
