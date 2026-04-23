class ProductSerializer
  include ApplicationSerializer

  attributes :id, :name, :slug, :description, :price, :image_url, :is_active, :created_at, :updated_at,
             :avg_rating, :review_count

  attribute :category do
    CategorySerializer.new(object.category).as_json
  end
end