class ApplicationController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: { error: 'Not found', message: e.message }, status: :not_found
  end

  rescue_from ActiveRecord::RecordInvalid do |e|
    render json: { error: 'Validation failed', errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: 'Bad request', message: e.message }, status: :bad_request
  end

  private

  def pagination_meta(collection)
    {
      current_page:  collection.current_page,
      total_pages:   collection.total_pages,
      total_count:   collection.total_count,
      per_page:      collection.limit_value
    }
  end
end