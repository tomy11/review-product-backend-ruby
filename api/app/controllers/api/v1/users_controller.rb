module Api
  module V1
    class UsersController < ApplicationController
      skip_before_action :authenticate_request

      def my_reviews
        reviews = @current_user.reviews.includes(:product).order(created_at: :desc)

        page = params[:page].to_i.positive? ? params[:page].to_i : 1
        limit = params[:limit].to_i.positive? ? params[:limit].to_i : 10
        offset = (page - 1) * limit

        total = reviews.count
        reviews = reviews.limit(limit).offset(offset)

        render_success(
          data: reviews.map { |r| ReviewSerializer.new(r).as_json },
          meta: {
            page: page,
            limit: limit,
            total: total,
            total_pages: (total.to_f / limit).ceil
          }
        )
      end
    end
  end
end