module Api
  module V1
    module Auth
      class RegisterController < ApplicationController
        skip_before_action :authenticate_request

        def create
          @user = User.new(user_params)

          if @user.save
            render_success(
              data: UserSerializer.new(@user).as_json,
              status: :created
            )
          else
            if User.exists?(email: user_params[:email])
              render_error("Email already exists", :conflict)
            else
              render_error("Validation failed", :unprocessable_entity, @user.errors.map do |e|
                { field: e.attribute, message: e.message }
              end)
            end
          end
        end

        private

        def user_params
          params.require(:user).permit(:email, :password, :name)
        end
      end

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

        private

        def user_params
          params.require(:user).permit(:email, :password)
        end
      end
    end
  end
end