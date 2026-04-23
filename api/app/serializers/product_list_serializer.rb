class ProductListSerializer
  include ApplicationSerializer

  attributes :id, :name, :slug, :price, :image_url
end