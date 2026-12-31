Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  devise_for :users, controllers: { sessions: "users/sessions" }

  resources :gardens, only: %i[index show create] do
    resources :distributions, only: :show do
      resource :claim, only: %i[create destroy]
      resources :dividends, only: :show do
        resource :payment, only: :create
        resource :receipt, only: :create
      end
    end
    resources :members, only: :show
    resources :pots, only: :show
    resources :contributions, only: %i[new create]
    resource :membership, only: :destroy, controller: 'garden_memberships'
  end

  resource :payid, only: :update

  mount RailsPulse::Engine => '/rails_pulse'

  root "home#show"
end
