class UploadsController < ApplicationController
  before_action :authenticate_user!

  # POST /upload/image
  def upload_image
    file = params[:file]
    unless file
      render json: { message: 'No file provided' }, status: :bad_request
      return
    end

    url = S3UploadService.upload(file, 'products')
    render json: { success: true, data: { url: url, filename: file.original_filename, size: file.size, mimetype: file.content_type }, message: 'Image uploaded successfully' }
  rescue S3UploadService::UploadError => e
    render json: { message: e.message }, status: :bad_request
  end

  # POST /upload/images
  def upload_images
    files = params[:files]
    unless files&.any?
      render json: { message: 'No files provided' }, status: :bad_request
      return
    end

    urls = files.map { |f| S3UploadService.upload(f, 'products') }
    render json: { success: true, data: { urls: urls, count: urls.length }, message: "#{urls.length} images uploaded successfully" }
  rescue S3UploadService::UploadError => e
    render json: { message: e.message }, status: :bad_request
  end

  # POST /upload/banner
  def upload_banner
    file = params[:file]
    unless file
      render json: { message: 'No file provided' }, status: :bad_request
      return
    end

    url = S3UploadService.upload(file, 'banners')
    render json: { success: true, data: { url: url, filename: file.original_filename, size: file.size, mimetype: file.content_type }, message: 'Banner uploaded successfully' }
  rescue S3UploadService::UploadError => e
    render json: { message: e.message }, status: :bad_request
  end

  # DELETE /upload/image
  def delete_image
    url = params[:url]
    unless url
      render json: { message: 'URL is required' }, status: :bad_request
      return
    end
    unless url.include?('apetify.s3.') || url.include?('s3.eu-west-1.amazonaws.com/apetify')
      render json: { message: 'Can only delete images from apetify S3 bucket' }, status: :bad_request
      return
    end

    S3UploadService.delete(url)
    render json: { success: true, message: 'Image deleted successfully' }
  end
end
