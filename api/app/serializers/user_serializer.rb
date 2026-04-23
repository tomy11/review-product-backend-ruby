class UserSerializer
  include ApplicationSerializer

  attributes :id, :email, :name, :avatar_url, :role, :created_at
end