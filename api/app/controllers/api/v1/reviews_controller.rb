module Api
  module V1
    class ReviewsController < ApplicationController
      skip_before_action :authenticate_request, except: [:destroy]

      def create
        product = Product.active.find_by(slug: params[:slug])

        return render_error("Product not found", :not_found) unless product

        @review = Review.new(review_params.merge(user_id: @current_user.id, product_id: product.id))

        if @review.save
          render_success(
            data: ReviewSerializer.new(@review).as_json,
            status: :created
          )
        else
          render_error("Validation failed", :unprocessable_entity, @review.errors.map do |e|
            { field: e.attribute, message: e.message }
          end)
        end
      end

      def index
        product = Product.find_by(slug: params[:slug])

        return render_error("Product not found", :not_found) unless product

        reviews = product.reviews.includes(:user).order(created_at: :desc)

        page = params[:page].to_i.positive? ? params[:page].to_i : 1
        limit = params[:limit].to_i.positive? ? params[:limit].to_i : 5
        offset = (page - 1) * limit

        total = reviews.count
        reviews = reviews.limit(limit).offset(offset)

        render_success(
          data: reviews.map { |r| ReviewSerializer.new(r).as_json },
          meta: {
            page: page,
            limit: limit,
            total: total,
            total_pages: (total.to_f / limit).ceil,
            avg_rating: product.avg_rating
          }
        )
      end

      def destroy
        @review = Review.find(params[:id])

        return render_error("Review not found", :not_found) unless @review

        if @review.user_id != @current_user.id
          return render_error("You can only delete your own reviews", :forbidden)
        end

        @review.destroy
        render_success(message: "Review deleted successfully")
      end

      private

      def review_params
        params.require(:review).permit(:rating, :comment)
      end
    end
  end
end