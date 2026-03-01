class ApplicationController < ActionController::API
  include Authenticatable

  after_action :wrap_response

  private

  def wrap_response
    return unless response.content_type =~ /application\/json/
    return if response.body.blank?

    body = JSON.parse(response.body)

    # If the response is already wrapped, we skip.
    return if body.is_a?(Hash) && (body.key?('success') || body.key?(:success))

    is_success = response.status < 400

    if is_success
      new_body = { success: true, data: body }
    else
      if body.is_a?(Hash) && body.key?('message')
        new_body = { success: false }.merge(body)
      else
        new_body = { success: false, message: body }
      end
    end

    response.body = new_body.to_json
  rescue JSON::ParserError
    # Ignore if body is not valid JSON
  end
end
