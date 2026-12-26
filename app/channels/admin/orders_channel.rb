class Admin::OrdersChannel < ApplicationCable::Channel
  # 관리자에게만, 자기 회사 지점의 주문만 보낸다
  def subscribed
    branch = current_user.admin? && Branch.find_by(id: params[:branch_id], company_id: current_user.branch.company_id)
    return reject unless branch

    stream_from self.class.stream_name_for(branch.id)
  end

  def self.stream_name_for(branch_id)
    "admin_orders:#{branch_id}"
  end
end
