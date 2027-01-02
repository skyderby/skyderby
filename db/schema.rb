# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2027_01_02_060001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "unaccent"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["checksum"], name: "index_active_storage_blobs_on_checksum"
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "app_store_purchases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "environment", null: false
    t.datetime "expires_at"
    t.string "original_transaction_id", null: false
    t.string "product_id", null: false
    t.datetime "purchased_at", null: false
    t.datetime "revoked_at"
    t.string "transaction_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["original_transaction_id"], name: "index_app_store_purchases_on_original_transaction_id", unique: true
    t.index ["user_id"], name: "index_app_store_purchases_on_user_id"
  end

  create_table "badges", id: :serial, force: :cascade do |t|
    t.date "achieved_at"
    t.integer "category", default: 0, null: false
    t.string "comment"
    t.timestamptz "created_at"
    t.integer "kind"
    t.string "name", limit: 510
    t.integer "profile_id"
    t.timestamptz "updated_at"
  end

  create_table "contribution_details", force: :cascade do |t|
    t.bigint "contribution_id", null: false
    t.datetime "created_at", null: false
    t.bigint "profile_id", null: false
    t.datetime "updated_at", null: false
    t.index ["contribution_id"], name: "index_contribution_details_on_contribution_id"
  end

  create_table "contributions", force: :cascade do |t|
    t.decimal "amount"
    t.datetime "created_at", null: false
    t.date "received_at"
    t.datetime "updated_at", null: false
  end

  create_table "countries", id: :serial, force: :cascade do |t|
    t.string "code", limit: 510
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.string "name", limit: 510
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["code"], name: "index_countries_on_code", unique: true
    t.index ["updated_at", "id"], name: "index_countries_on_updated_at_and_id"
  end

  create_table "event_competitors", id: :serial, force: :cascade do |t|
    t.bigint "alias_id"
    t.string "assigned_number"
    t.timestamptz "created_at"
    t.integer "event_id"
    t.string "name", limit: 510
    t.integer "profile_id"
    t.integer "rank"
    t.integer "section_id"
    t.integer "suit_id"
    t.bigint "team_id"
    t.timestamptz "updated_at"
    t.integer "user_id"
    t.index ["alias_id"], name: "index_event_competitors_on_alias_id"
    t.index ["event_id"], name: "index_event_competitors_on_event_id"
    t.index ["team_id"], name: "index_event_competitors_on_team_id"
  end

  create_table "event_entry_payments", force: :cascade do |t|
    t.integer "amount_cents", null: false
    t.datetime "created_at", null: false
    t.integer "entries", null: false
    t.string "kind", null: false
    t.bigint "pay_charge_id", null: false
    t.bigint "payable_id", null: false
    t.string "payable_type", null: false
    t.string "stripe_refund_id"
    t.datetime "updated_at", null: false
    t.index ["pay_charge_id", "kind"], name: "index_event_entry_payments_unique_purchase", unique: true, where: "((kind)::text = 'purchase'::text)"
    t.index ["pay_charge_id"], name: "index_event_entry_payments_on_pay_charge_id"
    t.index ["payable_type", "payable_id"], name: "index_event_entry_payments_on_payable"
    t.index ["stripe_refund_id"], name: "index_event_entry_payments_on_stripe_refund_id", unique: true, where: "(stripe_refund_id IS NOT NULL)"
  end

  create_table "event_reference_point_assignments", force: :cascade do |t|
    t.bigint "competitor_id"
    t.datetime "created_at", precision: nil, null: false
    t.bigint "reference_point_id"
    t.bigint "round_id"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["competitor_id"], name: "index_event_reference_point_assignments_on_competitor_id"
    t.index ["round_id", "competitor_id"], name: "index_reference_point_assignment_in_round_and_competitor", unique: true
    t.index ["round_id"], name: "index_event_reference_point_assignments_on_round_id"
  end

  create_table "event_reference_points", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "event_id"
    t.decimal "latitude", precision: 15, scale: 10
    t.decimal "longitude", precision: 15, scale: 10
    t.string "name"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["event_id"], name: "index_event_reference_points_on_event_id"
  end

  create_table "event_results", id: :serial, force: :cascade do |t|
    t.integer "competitor_id"
    t.timestamptz "created_at"
    t.decimal "exit_altitude", precision: 10, scale: 3
    t.datetime "exited_at", precision: nil
    t.integer "heading_within_window"
    t.boolean "penalized", default: false, null: false
    t.string "penalty_reason"
    t.integer "penalty_size"
    t.integer "profile_id"
    t.integer "pull_altitude"
    t.decimal "result", precision: 14, scale: 5
    t.decimal "result_net", precision: 10, scale: 2
    t.integer "round_id"
    t.integer "track_id"
    t.timestamptz "updated_at"
    t.datetime "validated_at"
    t.index ["profile_id"], name: "index_event_results_on_profile_id"
    t.index ["round_id", "competitor_id"], name: "index_event_results_on_round_id_and_competitor_id", unique: true
    t.index ["round_id"], name: "index_event_results_on_round_id"
  end

  create_table "event_rounds", id: :serial, force: :cascade do |t|
    t.datetime "completed_at", precision: nil
    t.timestamptz "created_at"
    t.integer "discipline"
    t.integer "event_id"
    t.integer "number"
    t.integer "profile_id"
    t.timestamptz "updated_at"
    t.index ["event_id"], name: "index_event_rounds_on_event_id"
  end

  create_table "event_sections", id: :serial, force: :cascade do |t|
    t.integer "event_id"
    t.string "name", limit: 510
    t.integer "order"
    t.index ["event_id"], name: "index_event_sections_on_event_id"
  end

  create_table "event_teams", force: :cascade do |t|
    t.bigint "country_id"
    t.datetime "created_at", precision: nil, null: false
    t.bigint "event_id"
    t.string "name"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["event_id"], name: "index_event_teams_on_event_id"
  end

  create_table "events", id: :serial, force: :cascade do |t|
    t.boolean "apply_penalty_to_score"
    t.timestamptz "created_at"
    t.integer "designated_lane_start", default: 1, null: false
    t.boolean "is_official", default: false
    t.integer "lane_validation_stops_at", default: 0, null: false
    t.string "name", limit: 510
    t.integer "number_of_results_for_total"
    t.integer "place_id"
    t.bigint "profile_id"
    t.integer "range_from"
    t.integer "range_to"
    t.integer "responsible_id"
    t.integer "rules", default: 0
    t.date "starts_at"
    t.integer "status", default: 0
    t.timestamptz "updated_at"
    t.boolean "use_teams"
    t.integer "visibility", default: 0
    t.boolean "wind_cancellation", default: false
    t.index ["profile_id"], name: "index_events_on_profile_id"
  end

  create_table "flight_profile_playbacks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "month", null: false
    t.bigint "track_id", null: false
    t.bigint "user_id", null: false
    t.index ["track_id"], name: "index_flight_profile_playbacks_on_track_id"
    t.index ["user_id", "month", "track_id"], name: "index_flight_profile_playbacks_uniqueness", unique: true
  end

  create_table "free_pro_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "first_look", default: false, null: false
    t.bigint "track_id"
    t.bigint "user_id", null: false
    t.index ["track_id"], name: "index_free_pro_views_on_track_id"
    t.index ["user_id", "created_at"], name: "index_free_pro_views_on_user_id_and_created_at"
    t.index ["user_id", "track_id"], name: "index_free_pro_views_on_user_id_and_track_id", unique: true
    t.index ["user_id"], name: "index_free_pro_views_on_user_id"
  end

  create_table "gifted_subscriptions", force: :cascade do |t|
    t.bigint "app_store_purchase_id"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.bigint "google_play_purchase_id"
    t.bigint "granted_by_id"
    t.string "reason"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["app_store_purchase_id"], name: "index_gifted_subscriptions_on_app_store_purchase_id", unique: true
    t.index ["google_play_purchase_id"], name: "index_gifted_subscriptions_on_google_play_purchase_id", unique: true
    t.index ["user_id"], name: "index_gifted_subscriptions_on_user_id"
  end

  create_table "google_play_purchases", force: :cascade do |t|
    t.datetime "acknowledged_at"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.string "linked_purchase_token"
    t.string "order_id"
    t.string "product_id", null: false
    t.string "purchase_token", null: false
    t.datetime "purchased_at", null: false
    t.datetime "revoked_at"
    t.string "state", null: false
    t.boolean "test_purchase", default: false, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["linked_purchase_token"], name: "index_google_play_purchases_on_linked_purchase_token"
    t.index ["purchase_token"], name: "index_google_play_purchases_on_purchase_token", unique: true
    t.index ["user_id"], name: "index_google_play_purchases_on_user_id"
  end

  create_table "gps_recordings_archives", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "event_id", null: false
    t.string "event_type", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["event_type", "event_id"], name: "index_gps_recordings_archives_on_event"
    t.index ["event_type", "event_id"], name: "index_gps_recordings_archives_on_event_type_and_event_id", unique: true
  end

  create_table "impersonations", force: :cascade do |t|
    t.bigint "access_token_id"
    t.integer "admin_user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "ended_at"
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["access_token_id"], name: "index_impersonations_on_access_token_id", unique: true
    t.index ["admin_user_id"], name: "index_impersonations_on_admin_user_id"
    t.index ["user_id"], name: "index_impersonations_on_user_id"
  end

  create_table "jumps", force: :cascade do |t|
    t.string "aircraft"
    t.integer "canopy_seconds"
    t.uuid "client_uuid", default: -> { "gen_random_uuid()" }, null: false
    t.datetime "created_at", null: false
    t.timestamptz "deleted_at"
    t.integer "deployment_altitude"
    t.string "equipment"
    t.integer "exit_altitude"
    t.integer "freefall_seconds"
    t.string "jump_type"
    t.timestamptz "jumped_at", null: false
    t.integer "kind", default: 0, null: false
    t.text "notes"
    t.integer "number"
    t.integer "object_type"
    t.integer "place_id"
    t.string "place_name"
    t.integer "profile_id", null: false
    t.string "shared_with"
    t.integer "suit_id"
    t.integer "track_id"
    t.datetime "updated_at", null: false
    t.integer "wind_direction"
    t.integer "wind_strength"
    t.index ["place_id"], name: "index_jumps_on_place_id"
    t.index ["profile_id", "client_uuid"], name: "index_jumps_on_profile_id_and_client_uuid", unique: true
    t.index ["profile_id", "kind", "jumped_at"], name: "index_jumps_on_profile_id_and_kind_and_jumped_at"
    t.index ["suit_id"], name: "index_jumps_on_suit_id"
    t.index ["track_id"], name: "index_jumps_on_track_id", unique: true, where: "((track_id IS NOT NULL) AND (deleted_at IS NULL))"
  end

  create_table "manufacturers", id: :serial, force: :cascade do |t|
    t.boolean "active", default: false, null: false
    t.string "code", limit: 510
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.string "name", limit: 510
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["code"], name: "index_manufacturers_on_code", unique: true
    t.index ["updated_at", "id"], name: "index_manufacturers_on_updated_at_and_id"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.bigint "application_id", null: false
    t.string "code_challenge"
    t.string "code_challenge_method"
    t.datetime "created_at", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.bigint "resource_owner_id", null: false
    t.string "resource_owner_type", null: false
    t.datetime "revoked_at"
    t.string "scopes", default: "", null: false
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_type", "resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.bigint "application_id", null: false
    t.datetime "created_at", null: false
    t.integer "expires_in"
    t.string "previous_refresh_token", default: "", null: false
    t.string "refresh_token"
    t.bigint "resource_owner_id"
    t.string "resource_owner_type"
    t.datetime "revoked_at"
    t.string "scopes"
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_type", "resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.text "redirect_uri"
    t.string "scopes", default: "", null: false
    t.string "secret"
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "organizers", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at"
    t.integer "organizable_id"
    t.string "organizable_type"
    t.timestamptz "updated_at"
    t.bigint "user_id"
    t.index ["organizable_id"], name: "index_organizers_on_organizable_id"
    t.index ["user_id"], name: "index_organizers_on_user_id"
  end

  create_table "pay_charges", force: :cascade do |t|
    t.integer "amount", null: false
    t.integer "amount_refunded"
    t.integer "application_fee_amount"
    t.datetime "created_at", null: false
    t.string "currency"
    t.bigint "customer_id", null: false
    t.jsonb "data"
    t.jsonb "metadata"
    t.jsonb "object"
    t.string "processor_id", null: false
    t.string "stripe_account"
    t.bigint "subscription_id"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["customer_id", "processor_id"], name: "index_pay_charges_on_customer_id_and_processor_id", unique: true
    t.index ["subscription_id"], name: "index_pay_charges_on_subscription_id"
  end

  create_table "pay_customers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.boolean "default"
    t.datetime "deleted_at", precision: nil
    t.jsonb "object"
    t.bigint "owner_id"
    t.string "owner_type"
    t.string "processor", null: false
    t.string "processor_id"
    t.string "stripe_account"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["owner_type", "owner_id", "deleted_at"], name: "pay_customer_owner_index", unique: true
    t.index ["processor", "processor_id"], name: "index_pay_customers_on_processor_and_processor_id", unique: true
  end

  create_table "pay_merchants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.boolean "default"
    t.bigint "owner_id"
    t.string "owner_type"
    t.string "processor", null: false
    t.string "processor_id"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["owner_type", "owner_id", "processor"], name: "index_pay_merchants_on_owner_type_and_owner_id_and_processor"
  end

  create_table "pay_payment_methods", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.jsonb "data"
    t.boolean "default"
    t.string "payment_method_type"
    t.string "processor_id", null: false
    t.string "stripe_account"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["customer_id", "processor_id"], name: "index_pay_payment_methods_on_customer_id_and_processor_id", unique: true
  end

  create_table "pay_subscriptions", force: :cascade do |t|
    t.decimal "application_fee_percent", precision: 8, scale: 2
    t.datetime "created_at", null: false
    t.datetime "current_period_end", precision: nil
    t.datetime "current_period_start", precision: nil
    t.bigint "customer_id", null: false
    t.jsonb "data"
    t.datetime "ends_at", precision: nil
    t.jsonb "metadata"
    t.boolean "metered"
    t.string "name", null: false
    t.jsonb "object"
    t.string "pause_behavior"
    t.datetime "pause_resumes_at", precision: nil
    t.datetime "pause_starts_at", precision: nil
    t.string "payment_method_id"
    t.string "processor_id", null: false
    t.string "processor_plan", null: false
    t.integer "quantity", default: 1, null: false
    t.string "status", null: false
    t.string "stripe_account"
    t.datetime "trial_ends_at", precision: nil
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["customer_id", "processor_id"], name: "index_pay_subscriptions_on_customer_id_and_processor_id", unique: true
    t.index ["metered"], name: "index_pay_subscriptions_on_metered"
    t.index ["pause_starts_at"], name: "index_pay_subscriptions_on_pause_starts_at"
  end

  create_table "pay_webhooks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "event"
    t.string "event_type"
    t.string "processor"
    t.datetime "updated_at", null: false
  end

  create_table "performance_competition_series", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.bigint "responsible_id"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "visibility", default: 0, null: false
  end

  create_table "performance_competition_series_included_competitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.bigint "performance_competition_series_id"
    t.datetime "updated_at", null: false
  end

  create_table "performance_competition_series_rounds", force: :cascade do |t|
    t.boolean "completed", default: false, null: false
    t.datetime "created_at", null: false
    t.integer "discipline", default: 0, null: false
    t.integer "number"
    t.bigint "performance_competition_series_id"
    t.datetime "updated_at", null: false
    t.index ["performance_competition_series_id"], name: "index_rounds_on_performance_competition_series_id"
  end

  create_table "place_finish_lines", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.decimal "end_latitude", precision: 15, scale: 10
    t.decimal "end_longitude", precision: 15, scale: 10
    t.string "name"
    t.bigint "place_id"
    t.decimal "start_latitude", precision: 15, scale: 10
    t.decimal "start_longitude", precision: 15, scale: 10
    t.datetime "updated_at", precision: nil, null: false
    t.index ["place_id"], name: "index_place_finish_lines_on_place_id"
    t.index ["updated_at", "id"], name: "index_place_finish_lines_on_updated_at_and_id"
  end

  create_table "place_photos", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.bigint "place_id"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["place_id"], name: "index_place_photos_on_place_id"
  end

  create_table "place_submissions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "place_id", null: false
    t.bigint "track_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["place_id"], name: "index_place_submissions_on_place_id", unique: true
    t.index ["track_id"], name: "index_place_submissions_on_track_id"
    t.index ["user_id"], name: "index_place_submissions_on_user_id"
  end

  create_table "place_weather_data", id: :serial, force: :cascade do |t|
    t.datetime "actual_on", precision: nil
    t.decimal "altitude", precision: 10, scale: 4
    t.datetime "created_at", precision: nil, null: false
    t.bigint "place_id"
    t.datetime "updated_at", precision: nil, null: false
    t.decimal "wind_direction", precision: 5, scale: 2
    t.decimal "wind_speed", precision: 10, scale: 4
    t.index ["place_id", "actual_on"], name: "index_place_weather_data_on_place_id_and_actual_on"
  end

  create_table "places", id: :serial, force: :cascade do |t|
    t.integer "country_id"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.integer "kind", default: 0, null: false
    t.decimal "latitude", precision: 15, scale: 10
    t.decimal "longitude", precision: 15, scale: 10
    t.decimal "msl", precision: 5, scale: 1
    t.string "name", limit: 510
    t.string "time_zone"
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["updated_at", "id"], name: "index_places_on_updated_at_and_id"
  end

  create_table "profile_aliases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", limit: 510, null: false
    t.bigint "profile_id", null: false
    t.datetime "updated_at", null: false
    t.index ["profile_id"], name: "index_profile_aliases_on_profile_id"
  end

  create_table "profile_exit_performances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.timestamptz "last_recorded_at"
    t.bigint "profile_id", null: false
    t.jsonb "samples", default: [], null: false
    t.bigint "suit_id", null: false
    t.integer "tracks_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["profile_id", "suit_id"], name: "index_profile_exit_performances_on_profile_id_and_suit_id", unique: true
  end

  create_table "profile_follows", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "profile_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["profile_id"], name: "index_profile_follows_on_profile_id"
    t.index ["user_id", "profile_id"], name: "index_profile_follows_on_user_id_and_profile_id", unique: true
  end

  create_table "profiles", id: :serial, force: :cascade do |t|
    t.integer "country_id"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.boolean "donor", default: false, null: false
    t.string "first_name", limit: 510
    t.integer "gender"
    t.string "last_name", limit: 510
    t.string "name", limit: 510
    t.integer "owner_id"
    t.string "owner_type"
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["country_id"], name: "index_profiles_on_country_id"
    t.index ["country_id"], name: "user_profiles_country_id_idx"
    t.index ["owner_type", "owner_id"], name: "index_profiles_on_owner_type_and_owner_id"
  end

  create_table "qualification_jumps", id: :serial, force: :cascade do |t|
    t.decimal "canopy_time"
    t.integer "competitor_id"
    t.timestamptz "created_at", null: false
    t.integer "qualification_round_id"
    t.decimal "result", precision: 10, scale: 3
    t.decimal "start_time_in_seconds", precision: 17, scale: 3
    t.decimal "top_speed", precision: 6, scale: 2
    t.integer "track_id"
    t.timestamptz "updated_at", null: false
    t.index ["qualification_round_id", "competitor_id"], name: "index_qualification_jumps_on_round_and_competitor", unique: true
  end

  create_table "qualification_rounds", id: :serial, force: :cascade do |t|
    t.boolean "completed", default: false, null: false
    t.timestamptz "created_at", null: false
    t.integer "order"
    t.integer "tournament_id"
    t.timestamptz "updated_at", null: false
    t.index ["tournament_id"], name: "index_qualification_rounds_on_tournament_id"
  end

  create_table "speed_skydiving_competition_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_speed_skydiving_competition_categories_on_event_id"
  end

  create_table "speed_skydiving_competition_competitors", force: :cascade do |t|
    t.bigint "alias_id"
    t.string "assigned_number"
    t.bigint "category_id"
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.bigint "profile_id"
    t.integer "rank"
    t.bigint "team_id"
    t.datetime "updated_at", null: false
    t.index ["alias_id"], name: "index_speed_skydiving_competition_competitors_on_alias_id"
    t.index ["category_id"], name: "index_speed_skydiving_competition_competitors_on_category_id"
    t.index ["event_id"], name: "index_speed_skydiving_competition_competitors_on_event_id"
    t.index ["profile_id"], name: "index_speed_skydiving_competition_competitors_on_profile_id"
    t.index ["team_id"], name: "index_speed_skydiving_competition_competitors_on_team_id"
  end

  create_table "speed_skydiving_competition_result_penalties", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "percent"
    t.string "reason"
    t.bigint "result_id"
    t.datetime "updated_at", null: false
    t.index ["result_id"], name: "index_speed_skydiving_competition_result_penalties_on_result_id"
  end

  create_table "speed_skydiving_competition_results", force: :cascade do |t|
    t.bigint "competitor_id"
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.float "exit_altitude"
    t.decimal "result", precision: 10, scale: 5
    t.bigint "round_id"
    t.bigint "track_id"
    t.datetime "updated_at", null: false
    t.decimal "window_end_altitude", precision: 10, scale: 3
    t.datetime "window_end_time", precision: nil
    t.decimal "window_start_altitude", precision: 10, scale: 3
    t.datetime "window_start_time", precision: nil
    t.index ["competitor_id", "round_id"], name: "speed_skydiving_results_by_competitor_and_rounds", unique: true
    t.index ["competitor_id"], name: "index_speed_skydiving_competition_results_on_competitor_id"
    t.index ["event_id"], name: "index_speed_skydiving_competition_results_on_event_id"
    t.index ["round_id"], name: "index_speed_skydiving_competition_results_on_round_id"
    t.index ["track_id"], name: "index_speed_skydiving_competition_results_on_track_id"
  end

  create_table "speed_skydiving_competition_rounds", force: :cascade do |t|
    t.datetime "completed_at", precision: nil
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.integer "number", default: 1, null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_speed_skydiving_competition_rounds_on_event_id"
  end

  create_table "speed_skydiving_competition_series", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "responsible_id"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "visibility", default: 0, null: false
    t.index ["responsible_id"], name: "index_speed_skydiving_competition_series_on_responsible_id"
  end

  create_table "speed_skydiving_competition_series_included_competitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "speed_skydiving_competition_id"
    t.bigint "speed_skydiving_competition_series_id"
    t.datetime "updated_at", null: false
    t.index ["speed_skydiving_competition_id"], name: "index_included_competitions_on_competition_id"
    t.index ["speed_skydiving_competition_series_id"], name: "index_included_competitions_on_competition_series_id"
  end

  create_table "speed_skydiving_competition_series_rounds", force: :cascade do |t|
    t.datetime "completed_at", precision: nil
    t.datetime "created_at", null: false
    t.integer "number", null: false
    t.bigint "speed_skydiving_competition_series_id"
    t.datetime "updated_at", null: false
    t.index ["speed_skydiving_competition_series_id"], name: "index_rounds_on_speed_skydiving_competition_series_id"
  end

  create_table "speed_skydiving_competition_teams", force: :cascade do |t|
    t.bigint "country_id"
    t.datetime "created_at", null: false
    t.bigint "event_id"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_speed_skydiving_competition_teams_on_event_id"
  end

  create_table "speed_skydiving_competitions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_official", default: false, null: false
    t.string "name"
    t.bigint "place_id"
    t.bigint "responsible_id"
    t.date "starts_at"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.boolean "use_teams", default: false, null: false
    t.integer "visibility", default: 0, null: false
    t.index ["place_id"], name: "index_speed_skydiving_competitions_on_place_id"
    t.index ["responsible_id"], name: "index_speed_skydiving_competitions_on_responsible_id"
  end

  create_table "sponsors", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at", null: false
    t.string "name", limit: 510
    t.integer "sponsorable_id"
    t.string "sponsorable_type"
    t.timestamptz "updated_at", null: false
    t.string "website", limit: 510
    t.index ["sponsorable_id", "sponsorable_type"], name: "index_sponsors_on_sponsorable_id_and_sponsorable_type"
    t.index ["sponsorable_id"], name: "event_sponsors_event_id_idx"
    t.index ["sponsorable_id"], name: "index_sponsors_on_sponsorable_id"
  end

  create_table "suit_exit_performances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "jumps_count", default: 0, null: false
    t.integer "pilots_count", default: 0, null: false
    t.jsonb "samples", default: [], null: false
    t.bigint "suit_id", null: false
    t.datetime "updated_at", null: false
    t.index ["suit_id"], name: "index_suit_exit_performances_on_suit_id", unique: true
  end

  create_table "suits", id: :serial, force: :cascade do |t|
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.text "description"
    t.integer "kind", default: 0
    t.integer "manufacturer_id"
    t.string "name", limit: 510
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["manufacturer_id"], name: "index_suits_on_manufacturer_id"
    t.index ["updated_at", "id"], name: "index_suits_on_updated_at_and_id"
  end

  create_table "sync_tombstones", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "record_id", null: false
    t.string "resource", null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_sync_tombstones_on_deleted_at"
    t.index ["resource", "deleted_at"], name: "index_sync_tombstones_on_resource_and_deleted_at"
  end

  create_table "terrain_profile_measurements", force: :cascade do |t|
    t.integer "altitude"
    t.integer "distance"
    t.integer "terrain_profile_id"
    t.index ["terrain_profile_id"], name: "index_terrain_profile_measurements_on_terrain_profile_id"
  end

  create_table "terrain_profile_shares", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "terrain_profile_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["terrain_profile_id", "user_id"], name: "index_terrain_profile_shares_on_terrain_profile_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_terrain_profile_shares_on_user_id"
  end

  create_table "terrain_profiles", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "name"
    t.bigint "place_id"
    t.datetime "published_at"
    t.bigint "track_id"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "user_id"
    t.index ["place_id"], name: "index_terrain_profiles_on_place_id"
    t.index ["track_id"], name: "index_terrain_profiles_on_track_id"
    t.index ["user_id"], name: "index_terrain_profiles_on_user_id"
  end

  create_table "tournament_competitors", id: :serial, force: :cascade do |t|
    t.bigint "alias_id"
    t.timestamptz "created_at", null: false
    t.string "disqualification_reason"
    t.boolean "is_disqualified"
    t.integer "profile_id"
    t.integer "suit_id"
    t.integer "tournament_id"
    t.timestamptz "updated_at", null: false
    t.index ["alias_id"], name: "index_tournament_competitors_on_alias_id"
    t.index ["tournament_id"], name: "index_tournament_competitors_on_tournament_id"
  end

  create_table "tournament_match_slots", id: :serial, force: :cascade do |t|
    t.integer "competitor_id"
    t.timestamptz "created_at", null: false
    t.integer "earn_medal"
    t.boolean "is_disqualified"
    t.boolean "is_lucky_looser"
    t.boolean "is_winner"
    t.integer "match_id"
    t.string "notes", limit: 510
    t.decimal "result", precision: 10, scale: 3
    t.datetime "start_time", precision: 3
    t.integer "track_id"
    t.timestamptz "updated_at", null: false
  end

  create_table "tournament_matches", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at", null: false
    t.integer "match_type", default: 0, null: false
    t.integer "position"
    t.integer "round_id"
    t.decimal "start_time_in_seconds", precision: 17, scale: 3
    t.timestamptz "updated_at", null: false
    t.index ["round_id"], name: "index_tournament_matches_on_round_id"
  end

  create_table "tournament_rounds", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at", null: false
    t.integer "order"
    t.integer "tournament_id"
    t.timestamptz "updated_at", null: false
    t.index ["tournament_id"], name: "index_tournament_rounds_on_tournament_id"
  end

  create_table "tournaments", id: :serial, force: :cascade do |t|
    t.integer "bracket_size"
    t.timestamptz "created_at", null: false
    t.integer "discipline"
    t.bigint "finish_line_id"
    t.boolean "has_qualification"
    t.string "name", limit: 510
    t.integer "place_id"
    t.integer "profile_id"
    t.integer "qualification_scoring", default: 0, null: false
    t.integer "responsible_id"
    t.date "starts_at"
    t.integer "status", default: 0, null: false
    t.timestamptz "updated_at", null: false
    t.integer "visibility", default: 0, null: false
    t.index ["finish_line_id"], name: "index_tournaments_on_finish_line_id"
    t.index ["profile_id"], name: "index_tournaments_on_profile_id"
  end

  create_table "track_bookmarks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "track_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["track_id"], name: "index_track_bookmarks_on_track_id"
    t.index ["user_id", "track_id"], name: "index_track_bookmarks_on_user_id_and_track_id", unique: true
  end

  create_table "track_debriefs", force: :cascade do |t|
    t.text "content"
    t.decimal "cost_usd", precision: 10, scale: 5
    t.datetime "created_at", null: false
    t.string "discipline_key", null: false
    t.text "error"
    t.jsonb "evidence", default: {}, null: false
    t.integer "feedback"
    t.text "feedback_comment"
    t.string "fingerprint", null: false
    t.datetime "generated_at"
    t.float "generation_seconds"
    t.jsonb "inputs", default: {}, null: false
    t.string "inputs_digest", null: false
    t.string "locale", null: false
    t.string "model"
    t.integer "other_track_id"
    t.string "prompt_version"
    t.integer "status", default: 0, null: false
    t.string "strategy", default: "opus_single", null: false
    t.integer "track_id", null: false
    t.datetime "updated_at", null: false
    t.jsonb "usage"
    t.integer "user_id"
    t.index ["track_id", "discipline_key", "strategy", "locale", "created_at"], name: "index_track_debriefs_lookup"
    t.index ["user_id"], name: "index_track_debriefs_on_user_id"
  end

  create_table "track_exit_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "distances", default: [], null: false
    t.bigint "profile_id", null: false
    t.timestamptz "recorded_at", null: false
    t.float "reference_distance", null: false
    t.bigint "suit_id", null: false
    t.bigint "track_id", null: false
    t.datetime "updated_at", null: false
    t.index ["profile_id", "suit_id", "recorded_at"], name: "idx_on_profile_id_suit_id_recorded_at_0f4c43b88c"
    t.index ["track_id"], name: "index_track_exit_profiles_on_track_id", unique: true
  end

  create_table "track_files", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at", null: false
    t.timestamptz "updated_at", null: false
  end

  create_table "track_points", primary_key: "track_id", id: :integer, default: nil, force: :cascade do |t|
    t.float "abs_altitude", array: true
    t.float "distance", null: false, array: true
    t.float "elevation", array: true
    t.timestamptz "gps_time", null: false, array: true
    t.float "h_speed", null: false, array: true
    t.float "horizontal_accuracy", limit: 24, array: true
    t.decimal "latitude", precision: 15, scale: 10, null: false, array: true
    t.decimal "longitude", precision: 15, scale: 10, null: false, array: true
    t.float "speed_accuracy", limit: 24, array: true
    t.float "v_speed", null: false, array: true
    t.float "vertical_accuracy", limit: 24, array: true
  end

  create_table "track_reference_points", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "latitude", precision: 15, scale: 10, null: false
    t.decimal "longitude", precision: 15, scale: 10, null: false
    t.bigint "track_id", null: false
    t.datetime "updated_at", null: false
    t.index ["track_id"], name: "index_track_reference_points_on_track_id", unique: true
  end

  create_table "track_results", id: :serial, force: :cascade do |t|
    t.integer "discipline"
    t.integer "range_from"
    t.integer "range_to"
    t.float "result"
    t.integer "track_id"
    t.string "variant", null: false
    t.index ["track_id", "discipline", "variant"], name: "index_track_results_on_track_id_and_discipline_and_variant", unique: true
    t.index ["track_id"], name: "index_track_results_on_track_id"
  end

  create_table "track_sensor_samples", force: :cascade do |t|
    t.float "ax", null: false
    t.float "ay", null: false
    t.float "az", null: false
    t.decimal "gps_time_in_seconds", precision: 17, scale: 3, null: false
    t.integer "track_id", null: false
    t.index ["track_id", "gps_time_in_seconds"], name: "index_track_sensor_samples_on_track_id_and_gps_time_in_seconds"
  end

  create_table "track_sensor_series", primary_key: "track_id", id: :integer, default: nil, force: :cascade do |t|
    t.float "ax", limit: 24, null: false, array: true
    t.float "ay", limit: 24, null: false, array: true
    t.float "az", limit: 24, null: false, array: true
    t.timestamptz "gps_time", null: false, array: true
  end

  create_table "track_videos", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at"
    t.integer "track_id"
    t.decimal "track_offset", precision: 10, scale: 2
    t.timestamptz "updated_at"
    t.string "url", limit: 510
    t.string "video_code", limit: 510
    t.decimal "video_offset", precision: 10, scale: 2
    t.index ["track_id"], name: "index_track_videos_on_track_id"
  end

  create_table "tracks", id: :serial, force: :cascade do |t|
    t.uuid "client_uuid"
    t.text "comment"
    t.timestamptz "created_at"
    t.decimal "data_frequency", precision: 3, scale: 1
    t.timestamptz "deployed_at"
    t.boolean "disqualified_from_online_competitions", default: false, null: false
    t.timestamptz "exited_at"
    t.json "flares"
    t.boolean "ge_enabled", default: true
    t.integer "gps_type", default: 0
    t.decimal "ground_level", precision: 5, scale: 1, default: "0.0"
    t.integer "kind", default: 0
    t.timestamptz "landed_at"
    t.string "location", limit: 510
    t.jsonb "missing_ranges"
    t.string "missing_suit_name", limit: 510
    t.string "name", limit: 510
    t.bigint "owner_id"
    t.string "owner_type"
    t.integer "place_id"
    t.text "private_note"
    t.integer "profile_id"
    t.timestamptz "recorded_at"
    t.date "recorded_on"
    t.boolean "require_range_review", default: false, null: false
    t.integer "suit_id"
    t.integer "track_file_id"
    t.timestamptz "updated_at"
    t.integer "user_id"
    t.integer "visibility", default: 0
    t.index ["owner_type", "owner_id", "client_uuid"], name: "index_tracks_on_owner_type_and_owner_id_and_client_uuid", unique: true, where: "(client_uuid IS NOT NULL)"
    t.index ["owner_type", "owner_id"], name: "index_tracks_on_owner_type_and_owner_id"
    t.index ["place_id"], name: "index_tracks_on_place_id"
    t.index ["profile_id"], name: "index_tracks_on_profile_id"
    t.index ["suit_id"], name: "index_tracks_on_suit_id"
    t.index ["user_id"], name: "index_tracks_on_user_id"
  end

  create_table "user_identities", force: :cascade do |t|
    t.string "apple_refresh_token"
    t.datetime "created_at", null: false
    t.string "email"
    t.boolean "private_email", default: false, null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["provider", "uid"], name: "index_user_identities_on_provider_and_uid", unique: true
    t.index ["user_id"], name: "index_user_identities_on_user_id"
  end

  create_table "user_settings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "dashboard_female_rankings", default: false, null: false
    t.boolean "dashboard_logbook", default: true, null: false
    t.string "dashboard_mode"
    t.integer "default_chart_view", default: 0, null: false
    t.integer "default_units", default: 0, null: false
    t.string "journal_period", default: "1y", null: false
    t.integer "speed_skydiving_units", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_settings_on_user_id", unique: true
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.timestamptz "confirmation_sent_at"
    t.string "confirmation_token", limit: 510
    t.timestamptz "confirmed_at"
    t.timestamptz "created_at"
    t.timestamptz "current_sign_in_at"
    t.string "current_sign_in_ip", limit: 510
    t.string "email", limit: 510, default: "", null: false
    t.string "encrypted_password", limit: 510, default: "", null: false
    t.timestamptz "last_sign_in_at"
    t.string "last_sign_in_ip", limit: 510
    t.boolean "password_set", default: false, null: false
    t.string "provider"
    t.timestamptz "remember_created_at"
    t.timestamptz "reset_password_sent_at"
    t.string "reset_password_token", limit: 510
    t.string "roles", default: [], array: true
    t.integer "sign_in_count", default: 0, null: false
    t.boolean "subscribed", default: false, null: false
    t.string "uid"
    t.string "unconfirmed_email", limit: 510
    t.timestamptz "updated_at"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.unique_constraint ["confirmation_token"], name: "users_confirmation_token_key"
    t.unique_constraint ["email"], name: "users_email_key"
    t.unique_constraint ["reset_password_token"], name: "users_reset_password_token_key"
  end

  create_table "virtual_competition_custom_intervals", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "name"
    t.datetime "period_from", precision: nil
    t.datetime "period_to", precision: nil
    t.string "slug"
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "virtual_competition_id"
    t.index ["virtual_competition_id"], name: "index_custom_intervals_on_virtual_competition_id"
  end

  create_table "virtual_competition_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "virtual_competition_id", null: false
    t.index ["virtual_competition_id", "name"], name: "idx_on_virtual_competition_id_name_858909f974", unique: true
  end

  create_table "virtual_competition_disciplines", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "discipline", null: false
    t.integer "parameter", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.string "results_sort_order", default: "descending", null: false
    t.datetime "updated_at", null: false
    t.integer "virtual_competition_id", null: false
    t.index ["virtual_competition_id"], name: "index_vc_disciplines_on_competition"
  end

  create_table "virtual_competition_favorites", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "virtual_competition_id", null: false
    t.index ["user_id", "virtual_competition_id"], name: "idx_on_user_id_virtual_competition_id_850391d33d", unique: true
    t.index ["virtual_competition_id"], name: "index_virtual_competition_favorites_on_virtual_competition_id"
  end

  create_table "virtual_competition_groups", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at"
    t.boolean "cumulative", default: false, null: false
    t.boolean "featured", default: false, null: false
    t.string "name", limit: 510
    t.timestamptz "updated_at"
  end

  create_table "virtual_competition_participants", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.bigint "category_id"
    t.datetime "created_at", null: false
    t.integer "profile_id", null: false
    t.datetime "tracks_scanned_at"
    t.datetime "updated_at", null: false
    t.integer "virtual_competition_id", null: false
    t.index ["category_id"], name: "index_virtual_competition_participants_on_category_id"
    t.index ["profile_id"], name: "index_virtual_competition_participants_on_profile_id"
    t.index ["virtual_competition_id", "profile_id"], name: "index_vc_participants_on_competition_and_profile", unique: true
  end

  create_table "virtual_competition_results", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at"
    t.bigint "discipline_id"
    t.float "highest_gr", default: 0.0
    t.float "highest_speed", default: 0.0
    t.float "result", default: 0.0
    t.integer "track_id"
    t.timestamptz "updated_at"
    t.integer "virtual_competition_id"
    t.boolean "wind_cancelled", default: false, null: false
    t.index ["track_id"], name: "index_virtual_competition_results_on_track_id"
    t.index ["virtual_competition_id", "track_id", "discipline_id", "wind_cancelled"], name: "index_results_on_competition_track_discipline", unique: true, nulls_not_distinct: true
    t.index ["virtual_competition_id"], name: "index_virtual_competition_results_on_virtual_competition_id"
  end

  create_table "virtual_competition_top_entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "entered_at", null: false
    t.integer "profile_id", null: false
    t.integer "rank", null: false
    t.integer "track_id", null: false
    t.datetime "updated_at", null: false
    t.integer "virtual_competition_id", null: false
    t.integer "year", null: false
    t.index ["entered_at"], name: "index_virtual_competition_top_entries_on_entered_at"
    t.index ["profile_id"], name: "index_virtual_competition_top_entries_on_profile_id"
    t.index ["track_id"], name: "index_virtual_competition_top_entries_on_track_id"
    t.index ["virtual_competition_id", "track_id", "year"], name: "index_vc_top_entries_uniqueness", unique: true
  end

  create_table "virtual_competitions", id: :serial, force: :cascade do |t|
    t.timestamptz "created_at"
    t.integer "default_view", default: 0, null: false
    t.integer "discipline"
    t.integer "discipline_parameter", default: 0
    t.boolean "display_highest_gr"
    t.boolean "display_highest_speed"
    t.boolean "display_on_start_page"
    t.boolean "featured", default: false, null: false
    t.bigint "finish_line_id"
    t.integer "group_id"
    t.integer "interval_type", default: 0, null: false
    t.integer "jumps_kind"
    t.boolean "members_only", default: false, null: false
    t.string "name", limit: 510
    t.date "period_from"
    t.date "period_to"
    t.integer "place_id"
    t.integer "range_from", default: 0
    t.integer "range_to", default: 0
    t.string "results_sort_order", default: "descending", null: false
    t.boolean "split_by_categories", default: false, null: false
    t.integer "suits_kind"
    t.timestamptz "updated_at"
    t.integer "visibility", default: 0, null: false
    t.index ["finish_line_id"], name: "index_virtual_competitions_on_finish_line_id"
    t.index ["place_id"], name: "index_virtual_competitions_on_place_id"
  end

  create_table "weather_fetching_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "error_description"
    t.datetime "time"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "app_store_purchases", "users"
  add_foreign_key "badges", "profiles"
  add_foreign_key "contribution_details", "contributions"
  add_foreign_key "contribution_details", "profiles"
  add_foreign_key "event_competitors", "event_teams", column: "team_id"
  add_foreign_key "event_competitors", "profile_aliases", column: "alias_id"
  add_foreign_key "event_competitors", "profiles"
  add_foreign_key "event_entry_payments", "pay_charges"
  add_foreign_key "event_results", "tracks"
  add_foreign_key "event_teams", "countries"
  add_foreign_key "flight_profile_playbacks", "tracks", on_delete: :cascade
  add_foreign_key "flight_profile_playbacks", "users", on_delete: :cascade
  add_foreign_key "free_pro_views", "tracks", on_delete: :nullify
  add_foreign_key "free_pro_views", "users"
  add_foreign_key "gifted_subscriptions", "app_store_purchases"
  add_foreign_key "gifted_subscriptions", "google_play_purchases"
  add_foreign_key "gifted_subscriptions", "users"
  add_foreign_key "gifted_subscriptions", "users", column: "granted_by_id"
  add_foreign_key "google_play_purchases", "users"
  add_foreign_key "impersonations", "oauth_access_tokens", column: "access_token_id", on_delete: :nullify
  add_foreign_key "impersonations", "users", column: "admin_user_id", on_delete: :cascade
  add_foreign_key "impersonations", "users", on_delete: :cascade
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
  add_foreign_key "pay_charges", "pay_customers", column: "customer_id"
  add_foreign_key "pay_charges", "pay_subscriptions", column: "subscription_id"
  add_foreign_key "pay_payment_methods", "pay_customers", column: "customer_id"
  add_foreign_key "pay_subscriptions", "pay_customers", column: "customer_id"
  add_foreign_key "performance_competition_series", "users", column: "responsible_id"
  add_foreign_key "performance_competition_series_included_competitions", "events"
  add_foreign_key "performance_competition_series_included_competitions", "performance_competition_series"
  add_foreign_key "performance_competition_series_rounds", "performance_competition_series"
  add_foreign_key "place_finish_lines", "places"
  add_foreign_key "place_weather_data", "places"
  add_foreign_key "profile_aliases", "profiles"
  add_foreign_key "profile_follows", "profiles", on_delete: :cascade
  add_foreign_key "profile_follows", "users", on_delete: :cascade
  add_foreign_key "profiles", "countries", deferrable: :deferred
  add_foreign_key "qualification_jumps", "qualification_rounds"
  add_foreign_key "qualification_jumps", "tracks"
  add_foreign_key "speed_skydiving_competition_categories", "speed_skydiving_competitions", column: "event_id"
  add_foreign_key "speed_skydiving_competition_competitors", "profile_aliases", column: "alias_id"
  add_foreign_key "speed_skydiving_competition_competitors", "profiles"
  add_foreign_key "speed_skydiving_competition_competitors", "speed_skydiving_competition_categories", column: "category_id"
  add_foreign_key "speed_skydiving_competition_competitors", "speed_skydiving_competition_teams", column: "team_id"
  add_foreign_key "speed_skydiving_competition_competitors", "speed_skydiving_competitions", column: "event_id"
  add_foreign_key "speed_skydiving_competition_result_penalties", "speed_skydiving_competition_results", column: "result_id"
  add_foreign_key "speed_skydiving_competition_results", "speed_skydiving_competition_competitors", column: "competitor_id"
  add_foreign_key "speed_skydiving_competition_results", "speed_skydiving_competition_rounds", column: "round_id"
  add_foreign_key "speed_skydiving_competition_results", "speed_skydiving_competitions", column: "event_id"
  add_foreign_key "speed_skydiving_competition_results", "tracks"
  add_foreign_key "speed_skydiving_competition_rounds", "speed_skydiving_competitions", column: "event_id"
  add_foreign_key "speed_skydiving_competition_teams", "countries"
  add_foreign_key "speed_skydiving_competition_teams", "speed_skydiving_competitions", column: "event_id"
  add_foreign_key "speed_skydiving_competitions", "places"
  add_foreign_key "speed_skydiving_competitions", "users", column: "responsible_id"
  add_foreign_key "tournament_competitors", "profile_aliases", column: "alias_id"
  add_foreign_key "tournament_competitors", "profiles"
  add_foreign_key "tournaments", "place_finish_lines", column: "finish_line_id"
  add_foreign_key "tournaments", "profiles"
  add_foreign_key "track_bookmarks", "tracks", on_delete: :cascade
  add_foreign_key "track_bookmarks", "users", on_delete: :cascade
  add_foreign_key "track_debriefs", "tracks", column: "other_track_id", on_delete: :cascade
  add_foreign_key "track_debriefs", "tracks", on_delete: :cascade
  add_foreign_key "track_debriefs", "users", on_delete: :cascade
  add_foreign_key "track_points", "tracks", on_delete: :cascade
  add_foreign_key "track_reference_points", "tracks"
  add_foreign_key "track_sensor_samples", "tracks", on_delete: :cascade
  add_foreign_key "track_sensor_series", "tracks", on_delete: :cascade
  add_foreign_key "tracks", "profiles"
  add_foreign_key "user_identities", "users", on_delete: :cascade
  add_foreign_key "user_settings", "users"
  add_foreign_key "virtual_competition_categories", "virtual_competitions", on_delete: :cascade
  add_foreign_key "virtual_competition_disciplines", "virtual_competitions"
  add_foreign_key "virtual_competition_favorites", "users", on_delete: :cascade
  add_foreign_key "virtual_competition_favorites", "virtual_competitions", on_delete: :cascade
  add_foreign_key "virtual_competition_participants", "profiles"
  add_foreign_key "virtual_competition_participants", "virtual_competition_categories", column: "category_id", on_delete: :nullify
  add_foreign_key "virtual_competition_participants", "virtual_competitions"
  add_foreign_key "virtual_competition_results", "virtual_competition_disciplines", column: "discipline_id"
  add_foreign_key "virtual_competition_top_entries", "profiles", on_delete: :cascade
  add_foreign_key "virtual_competition_top_entries", "tracks", on_delete: :cascade
  add_foreign_key "virtual_competition_top_entries", "virtual_competitions", on_delete: :cascade
  add_foreign_key "virtual_competitions", "place_finish_lines", column: "finish_line_id"
end
