class AuditLogsController < ApplicationController
  before_action :authenticate_user!

  def index
    logs = AuditLog.where(tenant_id: current_tenant_id).includes(:user)
    logs = logs.where(user_id: params[:userId]) if params[:userId].present?
    logs = logs.where(action: params[:action]) if params[:action].present?
    logs = logs.where(audit_module: params[:module]) if params[:module].present?
    logs = logs.where(entity_type: params[:entityType]) if params[:entityType].present?
    logs = logs.where("created_at >= ?", params[:startDate]) if params[:startDate].present?
    logs = logs.where("created_at <= ?", params[:endDate]) if params[:endDate].present?

    page = (params[:page] || 1).to_i
    limit = (params[:limit] || 20).to_i
    total = logs.count
    data = logs.order(created_at: :desc).offset((page - 1) * limit).limit(limit)

    render json: {
      data: data.as_json(include: { user: { only: [:id, :email, :first_name, :last_name] } }),
      pagination: { page: page, limit: limit, total: total, pages: (total.to_f / limit).ceil }
    }
  end

  def statistics
    logs = AuditLog.where(tenant_id: current_tenant_id)
    render json: {
      totalActions: logs.count,
      byModule: logs.group(:audit_module).count,
      byAction: logs.group(:action).count,
      topUsers: logs.group(:user_id).order('count_all DESC').limit(10).count
    }
  end

  def export_csv
    logs = AuditLog.where(tenant_id: current_tenant_id).includes(:user).order(created_at: :desc)
    csv = "Fecha,Usuario,Acción,Módulo,Entidad,Descripción,IP\n"
    logs.each do |log|
      csv += "#{log.created_at},#{log.user&.email},#{log.action},#{log.audit_module},#{log.entity_type},#{log.description},#{log.ip_address}\n"
    end
    send_data csv, filename: "audit_logs_#{Date.current}.csv", type: 'text/csv'
  end

  def destroy
    log = AuditLog.find_by(id: params[:id], tenant_id: current_tenant_id)
    unless log
      render json: { message: 'Audit log not found' }, status: :not_found
      return
    end
    log.destroy
    render json: { message: 'Audit log deleted' }
  end
end
