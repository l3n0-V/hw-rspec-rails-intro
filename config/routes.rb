Rails.application.routes.draw do
  get '/search', to: 'movies#search_tmdb', as: :search
  post '/add_movie', to: 'movies#add_movie', as: :add_movie
  resources :movies
  root :to => redirect('/movies')
end