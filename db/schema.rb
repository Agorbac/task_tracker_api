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

ActiveRecord::Schema[8.1].define(version: 2026_05_26_020329) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_system", default: false, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "task_instances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.integer "status", default: 0, null: false
    t.bigint "task_id", null: false
    t.datetime "time_override"
    t.datetime "updated_at", null: false
    t.index ["task_id", "date"], name: "index_task_instances_on_task_id_and_date", unique: true
    t.index ["task_id"], name: "index_task_instances_on_task_id"
  end

  create_table "task_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_task_tags_on_tag_id"
    t.index ["task_id", "tag_id"], name: "index_task_tags_on_task_id_and_tag_id", unique: true
    t.index ["task_id"], name: "index_task_tags_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.jsonb "recurrence_params", default: {}, null: false
    t.integer "recurrence_type", default: 0, null: false
    t.datetime "start_date"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["recurrence_params"], name: "index_tasks_on_recurrence_params", using: :gin
    t.index ["start_date"], name: "index_tasks_on_start_date"
    t.check_constraint "jsonb_typeof(recurrence_params) = 'object'::text", name: "check_recurrence_params_is_object"
  end

  add_foreign_key "task_instances", "tasks"
  add_foreign_key "task_tags", "tags"
  add_foreign_key "task_tags", "tasks"
end
