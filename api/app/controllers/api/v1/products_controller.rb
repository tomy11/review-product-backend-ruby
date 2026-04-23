module Api
  module V1
    class ProductsController < ApplicationController
      skip_before_action :authenticate_request

      def index
        products = Product.active

        products = products.joins(:category).where(categories: { slug: params[:category] }) if params[:category]

        products = case params[:sort]
                when "price:asc" then products.order(price: :asc)
                when "price:desc" then products.order(price: :desc)
                else products.order(created_at: :desc)
                end

        page = params[:page].to_i.positive? ? params[:page].to_i : 1
        limit = params[:limit].to_i.positive? ? params[:limit].to_i : 10
        offset = (page - 1) * limit

        total = products.count
        products = products.limit(limit).offset(offset)

        render_success(
          data: products.map { |p| ProductSerializer.new(p).as_json },
          meta: {
            page: page,
            limit: limit,
            total: total,
            total_pages: (total.to_f / limit).ceil
          }
        )
      end

      def show
        product = Product.includes(:category).active.find_by(slug: params[:slug])

        if product
          render_success(data: ProductSerializer.new(product).as_json)
        else
          render_error("Product not found", :not_found)
        end
      end
    end
  end
end