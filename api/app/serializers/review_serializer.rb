class ReviewSerializer
  include ApplicationSerializer

  attributes :id, :rating, :comment, :created_at, :updated_at

  attribute :user do
    UserSerializer.new(object.user).as_json
  end

  attribute :product_id do
    object.product_id
  end
end