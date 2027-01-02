require 'sidekiq/web'
require 'sidekiq/cron/web'

Skyderby::Application.routes.draw do
  get '/.well-known/apple-app-site-association', to: 'apple_app_site_associations#show', as: :apple_app_site_association
  get '/.well-known/assetlinks.json', to: 'android_asset_links#show', as: :android_asset_links
  mount ActionCable.server, at: '/cable'

  get '/.well-known/oauth-protected-resource(/mcp)', to: 'oauth/protected_resources#show',
                                                     as: :oauth_protected_resource, format: false
  get '/.well-known/oauth-authorization-server', to: 'oauth/authorization_servers#show',
                                                 as: :oauth_authorization_server, format: false

  use_doorkeeper

  post '/oauth/register', to: 'oauth/registrations#create', as: :oauth_registration
  resource :mcp, only: %i[show create destroy], controller: 'mcp'

  get '/up', to: 'rails/health#show'

  # Backward compatibility, app used to have locale in path, like
  # /ru/controller/
  # /en/controller/
  get '/:locale/*path',
      to: redirect('/%{path}', status: 302),
      locale: /#{I18n.available_locales.join('|')}/,
      format: false

  get '/:locale',
      to: redirect('/', status: 302),
      locale: /#{I18n.available_locales.join('|')}/,
      format: false

  get '/events/:id/*path', to: redirect('/events/performance/%{id}/%{path}'), constraints: { id: /\d+/ }
  get '/tournaments/:id/*path', to: redirect('/events/tournaments/%{id}/%{path}'), constraints: { id: /\d+/ }
  get '/tournaments/:id', to: redirect('/events/tournaments/%{id}'), constraints: { id: /\d+/ }
  get '/events/speed_skydiving/:id/results/:result_id/iframe',
      to: redirect('/events/speed_skydiving/%{id}/results/%{result_id}'),
      constraints: { id: /\d+/, result_id: /\d+/ }
  get '/competition_series(*path)', to: redirect('/performance_competition_series%{path}'), defaults: { path: '' }

  get '/track/:id', to: redirect('/tracks/%{id}'), constraints: { id: /\d+/ }
  get '/tracks/:id/google_maps', to: redirect('/tracks/%{id}/map'), constraints: { id: /\d+/ }
  get '/tracks/:id/google_earth', to: redirect('/tracks/%{id}'), constraints: { id: /\d+/ }
  get '/tracks/:id/globe', to: redirect('/tracks/%{id}'), constraints: { id: /\d+/ }
  get '/tracks/:id/replay', to: redirect('/tracks/%{id}/video'), constraints: { id: /\d+/ }

  get '/user_profiles/:id', to: 'profiles#show'

  get '/wingsuits/:id', to: redirect('/suits/%{id}'), constraints: { id: /\d+/ }
  get '/wingsuits', to: redirect('/suits')
  get '/site.webmanifest', to: 'static_pages#site_webmanifest', defaults: { format: :json }

  get '/manage', to: 'manage/dashboards#show'

  devise_for :users,
             controllers: { omniauth_callbacks: 'users/omniauth_callbacks',
                            registrations: 'users/registrations',
                            sessions: 'users/sessions',
                            passwords: 'users/passwords',
                            confirmations: 'users/confirmations' }

  post 'google_one_tap', to: 'users/google_one_tap#create'

  resources :subscriptions, only: [:index, :create] do
    collection do
      get :success
      post :billing_portal
    end
  end

  resources :gift_subscriptions, only: [:new, :create] do
    collection do
      get :success
    end
  end

  authenticate :user, lambda { |u| u.admin? } do
    mount Sidekiq::Web => '/manage/sidekiq'
  end

  scope module: :manage do
    resources :missing_places, only: :index
    resources :accounts, only: [:index, :show]
  end

  concern :sponsorable do
    resources :sponsors, only: [:new, :create, :destroy]
    scope module: :sponsors do
      resource :sponsors_copy, only: [:new, :create]
    end
  end

  concern :organizable do
    resources :organizers, only: %i[new create destroy]
  end

  concern :payable do
    resource :payments, only: %i[show create] do
      get :success, on: :collection
    end
  end

  namespace :api, module: :api, defaults: { format: :json } do
    namespace :v1, module: :v1 do
      resources :profiles, only: %i[index show update] do
        scope module: :profiles do
          collection do
            resource :current, only: :show
          end
          resource :overview, only: :show
          resource :follow, only: %i[create destroy]
        end
      end
      resources :virtual_competitions, only: %i[index show] do
        scope module: :virtual_competitions do
          collection do
            resources :groups, only: :show, as: :virtual_competition_groups do
              scope module: :groups do
                resources :categories, only: :show, param: :suit_kind
              end
            end
          end
          resource :overall, only: :show
          resources :years, only: :show, param: :year
          resources :periods, only: :show
          resources :person_details, only: :show, param: :profile_id
          resource :favorite, only: %i[create destroy]
          resources :participants, only: %i[index create update destroy]
        end
      end
      resource :dashboard, only: %i[show update]
      resource :feed, only: :show
      resource :billing_portal, only: :create
      resource :apple_session, only: :create
      resource :google_session, only: :create
      resources :identities, only: %i[index create destroy]
      resource :account, only: :destroy
      resources :places, only: :show do
        resource :weather_data, only: :show, module: :places
        resource :trajectories, only: :show, module: :places
        resources :photos, only: %i[create destroy], module: :places
      end
      resource :logbook, only: :show
      namespace :logbook do
        resource :track_import, only: %i[show create]
        resources :jumps, only: %i[index create update destroy] do
          resource :renumbering, only: :create, module: :jumps
        end
      end
      resource :flight_profiles, only: [] do
        resource :playback, only: %i[show create], module: :flight_profiles
      end
      resources :terrain_profiles, only: %i[index show create update destroy] do
        scope module: :terrain_profiles do
          resources :shares, only: %i[index create destroy]
        end
      end
      resources :users, only: :index
      resources :suits, only: %i[index show]
      resources :manufacturers, only: :show
      resources :sync, only: :show, param: :resource

      resources :tracks, only: %i[index show create update destroy] do
        scope module: :tracks do
          resource :points, only: :show
          resource :point_series, only: :show
          resource :pro_view, only: :create
          resource :bookmark, only: %i[create destroy]
          resource :download, only: :show
          resource :logbook_entry, only: :create
          resource :place, only: %i[new create]
          resource :reference_point, only: %i[show update destroy]
          resource :results, only: :show
          resource :weather_data, only: :show
        end
      end

      resources :impersonations, only: :create
      resource :impersonation, only: :destroy

      namespace :admin do
        resources :users, only: :index
      end

      namespace :app_store do
        resources :transactions, only: :create
        resources :notifications, only: :create
        resources :gifts, only: :create
      end

      namespace :google_play do
        resources :purchases, only: :create
        resources :gifts, only: :create
        resources :notifications, only: :create
      end

      resources :events, only: :show do
        scope module: :events do
          resources :rounds, only: [:index, :show] do
            scope module: :rounds do
              resources :reference_point_assignments, only: :create
            end
          end
          resources :competitors, only: :index
          resources :results, only: %i[index create] do
            resource :penalty, only: :update, module: :results
          end
          resources :reference_points, only: :index
          resources :teams, only: %i[index create update destroy]
        end
      end

      resources :competitions, only: :index

      resources :performance_competitions, only: %i[show create update] do
        scope module: :performance_competitions do
          resource :scoreboard, only: :show
          resource :open_scoreboard, only: :show
          resources :task_scoreboards, only: :show, param: :discipline
          resource :team_scoreboard, only: :show
          resource :deletion, only: :create
          resources :organizers, only: %i[create destroy]
          resources :categories, only: %i[create update destroy] do
            resource :position, only: :update, module: :categories
          end
          resources :competitors, only: %i[create update destroy]
          resource :competitors_copy, only: :create
          resource :results_copy, only: :create
          resources :rounds, only: %i[create update destroy]
          resources :results, only: %i[show create update destroy] do
            scope module: :results do
              resource :jump_range, only: :update
              resource :penalty, only: :update
              resource :validation, only: :update
            end
          end
          resource :track_upload, only: :create
          resources :reference_points, only: %i[create update destroy]
          resource :reference_points_import, only: :create
          resources :reference_point_assignments, only: :create
          resources :teams, only: %i[create update destroy]
          resources :lane_validations, only: :show
          resources :round_replays, only: :show
        end
      end

      resources :boogies, only: %i[show create update] do
        scope module: :boogies do
          resource :scoreboard, only: :show
          resource :deletion, only: :create
          resources :organizers, only: %i[create destroy]
          resources :categories, only: %i[create update destroy] do
            resource :position, only: :update, module: :categories
          end
          resources :competitors, only: %i[create update destroy]
          resources :rounds, only: %i[create destroy]
          resources :results, only: %i[create update destroy] do
            scope module: :results do
              resource :jump_range, only: :update
              resource :penalty, only: :update
            end
          end
        end
      end

      resources :speed_skydiving_competitions, only: %i[show create update] do
        scope module: :speed_skydiving_competitions do
          resource :scoreboard, only: :show
          resource :open_scoreboard, only: :show
          resource :team_scoreboard, only: :show
          resources :organizers, only: %i[create destroy]
          resources :categories, only: %i[create update destroy] do
            resource :position, only: :update, module: :categories
          end
          resources :competitors, only: %i[create update destroy]
          resources :rounds, only: %i[create update destroy]
          resources :results, only: %i[show create destroy] do
            scope module: :results do
              resource :jump_range, only: :update
              resource :penalties, only: :update
            end
          end
          resource :track_upload, only: :create
          resources :teams, only: %i[create update destroy]
        end
      end

      resources :tournaments, only: %i[show create update] do
        scope module: :tournaments do
          resource :bracket, only: :show
          resource :qualification, only: :show
          resources :organizers, only: %i[create destroy]
          resources :competitors, only: %i[create update destroy]
          resource :competitors_copy, only: :create
          resources :qualification_rounds, only: %i[create update destroy]
          resources :qualification_results, only: %i[create destroy] do
            resource :jump_range, only: :update, module: :qualification_results
          end
          resources :rounds, only: %i[create destroy] do
            resources :matches, only: :create, module: :rounds
          end
          resources :matches, only: %i[update destroy] do
            scope module: :matches do
              resource :position, only: :update
              resources :slots, only: [] do
                scope module: :slots do
                  resource :result, only: %i[create destroy]
                  resource :jump_range, only: :update
                end
              end
            end
          end
        end
      end

      resources :performance_competition_series, only: :show do
        resource :scoreboard, only: :show, module: :performance_competition_series
      end

      resources :speed_skydiving_competition_series, only: :show

      namespace :stats, module: :stats do
        resources :registrations, only: :index
      end
    end
  end

  resources :events, only: %i[index new show]
  resources :performance_competitions,
            path: 'events/performance',
            concerns: %i[sponsorable organizable payable],
            except: :index do
    scope module: :performance_competitions do
      resources :rounds, only: %i[create update destroy] do
        scope module: :rounds do
          resource :reference_point_assignments, only: %i[create destroy]
        end
      end

      resources :competitors, except: %i[index show]
      resource :competitors_copy, only: [:new, :create]
      resource :results_copy, only: [:new, :create]

      resources :categories, except: %i[index show] do
        member do
          patch 'move_upper'
          patch 'move_lower'
        end
      end

      resources :results do
        scope module: :results do
          resource :jump_range, only: %i[show update]
          resource :penalty, only: %i[show update]
          resource :validation, only: %i[update]
          resource :map, only: :show
        end
      end

      resources :reference_points do
        collection do
          resource :import, only: %i[new create], module: :reference_points, as: :reference_points_import
        end
      end
      resource :open_scoreboard, only: :show
      resource :display, controller: 'displays', only: :show
      resource :comparison, only: :create
      resource :designated_lane_start, only: :update
      resources :task_scoreboards, only: %i[index show]
      resources :teams
      resources :team_competitors, only: %i[new create destroy]
      resources :lane_validations, only: %i[index show]
      resources :round_replays, only: %i[index show]
      resources :reference_point_assignments, only: :create

      resource :deletion, only: [:new, :create]

      resource :track_upload, only: %i[new create]

      resource :downloads, only: :show do
        scope module: :downloads do
          resource :scoreboard, only: :show
          resource :open_event_scoreboard, only: :show
          resource :task_scoreboard, only: :show
          resource :team_standings, only: :show
          resource :gps_recordings, only: :show
        end
      end

      collection do
        resources :select_options, only: :index, as: :performance_competitions_select_options
      end
    end
  end

  resources :boogies, path: 'events/boogies', concerns: %i[sponsorable organizable], except: :index do
    scope module: :boogies do
      resources :competitors, except: %i[index show]

      resources :categories, except: %i[index show] do
        member do
          patch 'move_upper'
          patch 'move_lower'
        end
      end

      resources :rounds, only: %i[create update destroy]

      resources :results do
        scope module: :results do
          resource :jump_range, only: %i[show update]
          resource :penalty, only: %i[show update]
          resource :map, only: :show
        end
      end

      resource :deletion, only: %i[new create]
      resource :display, controller: 'displays', only: :show
    end
  end

  resources :speed_skydiving_competitions,
            path: '/events/speed_skydiving',
            concerns: %i[sponsorable organizable payable],
            except: :index do
    scope module: :speed_skydiving_competitions do
      resources :categories, except: %i[index show] do
        member do
          patch 'move_upper'
          patch 'move_lower'
        end
      end
      resources :competitors, except: %i[index show]
      resources :rounds, only: %i[create update destroy]
      resource :track_upload, only: %i[new create]
      resources :results, except: :index do
        scope module: :results do
          resource :penalties, only: %i[show new update]
          resource :jump_range, only: %i[show update]
        end
      end
      resources :teams
      resources :team_competitors, only: %i[new create destroy]
      resource :status, only: :update
      resource :unit_settings, only: :update
      resource :comparison, only: :create
      resource :open_scoreboard, only: :show
      resource :display, controller: 'displays', only: :show
      resource :downloads, only: :show do
        scope module: :downloads do
          resource :scoreboard, only: :show
          resource :open_event_scoreboard, only: :show
          resource :task_scoreboard, only: :show
          resource :team_standings, only: :show
          resource :gps_recordings, only: :show
        end
      end
    end
  end

  resources :track_files, only: %i[new create show] do
    scope module: :track_files do
      resource :track, only: :create
    end
  end

  resource :logbook, only: :show
  namespace :logbook do
    resource :dashboard_tile, only: :update
    resources :jumps, except: %i[index show] do
      resource :renumbering, only: :create, module: :jumps
    end
    resource :track_import, only: %i[new create]
    resource :export, only: :show
  end

  resources :tracks, only: [:index, :show, :edit, :update, :destroy] do
    scope module: :tracks do
      resource :chart_settings, only: :update
      resource :bookmark, only: %i[create destroy]
      resource :logbook_entry, only: :create
      resource :map, only: :show
      resource :video, only: [:new, :edit, :show, :create, :update, :destroy] do
        resource :chart_data, only: :show, module: :videos
      end
      resource :results, only: :show
      resources :comparisons, only: %i[new create]
      resources :debriefs, only: %i[index show create] do
        resource :regeneration, only: :create, module: :debriefs
        resource :feedback, only: :update, module: :debriefs
      end
      resource :download, only: :show
      resource :altitude_data, only: :show
      resource :weather_data
      resource :points, only: :show
      resource :head_position, only: :show
      resource :pro_view, only: :create
      resource :reference_point, only: [:show, :create, :update, :destroy]
      resource :place, only: [:new, :create]

      collection do
        resources :select_options, only: :index, as: :tracks_select_options
      end
    end
  end

  resources :users, only: [] do
    resource :masquerades, only: [:create, :destroy]
    scope module: :users do
      collection do
        resources :select_options, only: :index, as: :users_select_options
      end
    end
  end

  resources :profiles do
    scope module: :profiles do
      resources :badges, only: [:new, :create]
      resource :follow, only: %i[create destroy]
      resources :tracks, only: :index
      resources :videos, only: :index
      resource :avatar, only: [:new, :create]
      resource :merge, only: [:new, :create]
      resource :deletion, only: [:new, :create]
      resource :subscription, only: :show do
        resources :gifted_subscriptions, only: [:new, :create, :destroy]
      end
      collection do
        resources :select_options, only: :index, as: :profiles_select_options
        resources :name_options, only: :index, as: :profiles_name_options
      end
    end
  end
  resources :badges

  resource :flight_profiles, only: :show do
    resource :playback, only: :create, module: :flight_profiles
  end

  resources :terrain_profiles, path: 'terrain-profiles', except: :show do
    scope module: :terrain_profiles do
      resources :measurements, only: :index
      resources :shares, only: [:new, :create]

      collection do
        resources :select_options, only: :index, as: :terrain_profiles_select_options
      end
    end
  end

  resources :manufacturers do
    collection do
      resources :select_options, only: :index, as: :manufacturers_select_options, module: :manufacturers
    end
  end
  resources :suits, except: :index do
    scope module: :suits do
      resources :videos, only: :index
      resources :comparison_options, only: :index
    end

    collection do
      get '/', to: 'suits/overviews#show', constraints: ->(req) { req.params[:manufacturer_id].blank? }
      get '/', to: 'suits#index', constraints: ->(req) { req.params[:manufacturer_id].present? }
      resources :select_options, only: :index, as: :suits_select_options, module: :suits
    end
  end

  resources :countries do
    scope module: :countries do
      collection do
        resources :select_options, only: :index, as: :countries_select_options
      end
    end
  end

  resources :places do
    scope module: :places do
      resources :tracks, only: :index
      resources :videos, only: :index
      resource :trajectories, only: :show
      resources :finish_lines
      resources :photos
      resource :stats, only: :show
      resource :weather_data, only: :show

      collection do
        resources :select_options,
                  only: :index, path: 'finish_lines/select_options',
                  module: :finish_lines, as: :places_finish_lines_select_options
        resources :select_options, only: :index, as: :places_select_options
        resources :submissions, only: [:index, :show], as: :places_submissions
      end
    end

    resources :weather_data, only: [:index]
  end

  resources :virtual_competitions, concerns: :sponsorable do
    scope module: :virtual_competitions do
      collection do
        resources :groups, as: :virtual_competition_groups do
          scope module: :groups do
            resources :categories, only: :show, param: :suit_kind
          end
        end
      end

      resource :person_details, only: :show
      resource :overall, only: :show
      resource :comparison, only: :create
      resource :favorite, only: %i[create destroy]
      resources :year, only: :show, param: :year
      resources :periods, only: :show
      resources :participants, except: %i[show edit]
      resources :categories, only: %i[create update destroy]
    end
  end
  resources :virtual_comp_results

  resources :tournaments,
            path: 'events/tournaments',
            concerns: %i[sponsorable organizable payable],
            except: :index do
    scope module: :tournaments do
      resource :qualification, only: :show do
        scope module: :qualifications do
          resource :display, controller: 'displays', only: :show
          resource :comparison, only: :create

          resources :rounds, only: %i[create update destroy]

          resources :results, except: %i[index update] do
            scope module: :results do
              resource :jump_range, only: %i[show update]
            end
          end
        end
      end

      resources :rounds, only: %i[create destroy] do
        resources :matches, only: :create
      end
      resources :competitors
      resources :competitors_copies, only: %i[new create]
      resource :status, only: :update
      resources :matches do
        scope module: :matches do
          resource :position, only: :update
          resources :slots do
            scope module: :slots do
              resource :result, only: %i[new create show update destroy]
              resource :jump_range, only: %i[show update]
            end
          end
        end
      end

      collection do
        resources :select_options, only: :index, as: :tournaments_select_options
      end
    end
  end

  resources :performance_competition_series, only: :show
  resources :speed_skydiving_competition_series, only: :show
  resources :donations
  resources :weather_fetching_logs, only: :index

  resource :dashboard, only: :update
  resource :feed, only: :show

  namespace :journal do
    resource :comparison, only: :create
  end

  namespace :landing do
    resource  :featured_chart, only: :show
    resources :featured_tracks, only: :show, param: :key
    resource  :leaderboard,     only: :show
  end

  resource :support, only: :show
  resource :ai_connector, only: :show, path: 'ai-connector'
  resource :privacy, only: :show
  resource :flysight_config, only: :show, path: 'flysight-config'
  resource :terms, only: :show

  root 'static_pages#index'
end
