module ApplicationSerializer
  extend ActiveSupport::Concern

  included do
    include ActiveModel::Serialization
    include ActiveModel::Serializers::JSON
  end

  def as_json(options = {})
    super(options.reverse_merge!(only: nil, except: [:password_digest]))
  end
end