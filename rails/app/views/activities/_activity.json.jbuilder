json.extract! activity, :id, :user_id, :llama_id, :action, :created_at, :updated_at
json.url activity_url(activity, format: :json)
