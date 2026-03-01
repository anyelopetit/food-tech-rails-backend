class S3UploadService
  class UploadError < StandardError; end

  ALLOWED_MIME_TYPES = %w[image/jpeg image/jpg image/png image/webp image/gif].freeze
  MAX_FILE_SIZE = 5 * 1024 * 1024 # 5MB

  def self.upload(file, folder = 'products')
    validate_file!(file)

    unless client
      raise UploadError, 'S3 upload is not configured. Please configure AWS credentials or use URL-based images.'
    end

    extension = File.extname(file.original_filename)
    key = "#{folder}/#{SecureRandom.uuid}#{extension}"

    client.put_object(
      bucket: bucket_name,
      key: key,
      body: file.read,
      content_type: file.content_type
    )

    "https://#{bucket_name}.s3.#{region}.amazonaws.com/#{key}"
  rescue Aws::S3::Errors::ServiceError => e
    raise UploadError, "Failed to upload file to S3: #{e.message}"
  end

  def self.delete(file_url)
    return unless client
    uri = URI.parse(file_url)
    key = uri.path.sub(%r{^/}, '')
    client.delete_object(bucket: bucket_name, key: key)
  rescue Aws::S3::Errors::ServiceError => e
    Rails.logger.error("Error deleting from S3: #{e.message}")
  end

  private

  def self.validate_file!(file)
    unless ALLOWED_MIME_TYPES.include?(file.content_type)
      raise UploadError, 'Invalid file type. Only JPEG, PNG, WEBP, and GIF are allowed.'
    end

    if file.size > MAX_FILE_SIZE
      raise UploadError, 'File size exceeds 5MB limit.'
    end
  end

  def self.client
    @client ||= begin
      access_key = ENV['AWS_ACCESS_KEY_ID']
      secret_key = ENV['AWS_SECRET_ACCESS_KEY']
      return nil unless access_key && secret_key

      Aws::S3::Client.new(
        region: region,
        credentials: Aws::Credentials.new(access_key, secret_key)
      )
    end
  end

  def self.region
    ENV.fetch('AWS_REGION', 'eu-west-1')
  end

  def self.bucket_name
    ENV.fetch('AWS_S3_BUCKET', 'apetify')
  end
end
