module Api
  module V1
    class ApplicationController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods

      before_action :authenticate_request

      private

      def authenticate_request
        token = extract_token_from_header

        return render_error("Unauthorized", :unauthorized) unless token

        begin
          decoded = JWT.decode(token, JWT_SECRET, true, algorithm: "HS256").first
          @current_user = User.find_by(id: decoded["user_id"])

          return render_error("Unauthorized", :unauthorized) unless @current_user
        rescue JWT::DecodeError, JWT::ExpiredSignature
          render_error("Token expired or invalid", :unauthorized)
        end
      end

      def extract_token_from_header
        pattern = /^Bearer /
        header = request.headers["Authorization"]
        header.gsub(pattern, "") if header&.match(pattern)
      end

      def render_success(data:, message: nil, meta: nil, status: :ok)
        render json: {
          status: "success",
          data: data,
          meta: meta,
          message: message
        }.compact, status: status
      end

      def render_error(message, status: :bad_request, errors: nil)
        render json: {
          status: "error",
          message: message,
          errors: errors
        }.compact, status: status
      end
    end
  end
end