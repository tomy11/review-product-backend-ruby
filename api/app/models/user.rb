class User < ApplicationRecord
  has_secure_password

  enum :role, { user: "USER", admin: "ADMIN" }, default: :user

  has_many :reviews, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true

  def generate_tokens
    access_token = JWT.encode(
      { user_id: id, exp: Time.now.to_i + 3600 },
      JWT_SECRET,
      "HS256"
    )
    refresh_token = JWT.encode(
      { user_id: id, exp: Time.now.to_i + 86400 * 30 },
      JWT_SECRET,
      "HS256"
    )

    { access_token:, refresh_token:, expires_in: 3600 }
  end
end