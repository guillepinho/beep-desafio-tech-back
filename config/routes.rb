Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "stories", to: "stories#index"

  get "stories/search/:query", to: "stories#search"

  get "stories/:id", to: "stories#show_with_comments"

  mount ActionCable.server => "/ws/stories"
end
