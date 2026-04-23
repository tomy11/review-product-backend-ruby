module Api
  module V1
    module Auth
      class LoginController < ApplicationController
        skip_before_action :authenticate_request

        def create
          @user = User.find_by(email: params[:email])

          if @user&.authenticate(params[:password])
            tokens = @user.generate_tokens
            render_success(
              data: {
                access_token: tokens[:access_token],
                refresh_token: tokens[:refresh_token],
                expires_in: tokens[:expires_in],
                user: UserSerializer.new(@user).as_json
              }
            )
          else
            render_error("Invalid email or password", :unauthorized)
          end
        end
      end
    end
  end
end