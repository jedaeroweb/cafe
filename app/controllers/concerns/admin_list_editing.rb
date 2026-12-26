# 관리자 목록에서 바로 고치기: 끌어서 순서 바꾸기(sort), 표시/사용 스위치(toggle_enable)
module AdminListEditing
  extend ActiveSupport::Concern

  # PATCH /admin/xxx/sort  { ids: [3, 1, 2] }
  def sort
    model = listed_model
    authorize! :edit, model

    ids = Array(params[:ids]).map(&:to_i)
    records = sortable_records(ids)
    return head :unprocessable_content if ids.empty? || records.nil? || records.where(id: ids).count != ids.size

    model.sort_by_ids!(records, ids)
    head :no_content
  end

  # PATCH /admin/xxx/1/toggle_enable  { enable: true }
  def toggle_enable
    model = listed_model
    record = model.where(branch_id: session[:branch_id]).find(params[:id])
    authorize! :edit, record

    record.update_attribute(:enable, ActiveModel::Type::Boolean.new.cast(params.require(:enable).to_s))
    head :no_content
  end

  private

  def listed_model
    controller_name.classify.constantize
  end

  # 함께 순서를 매기는 범위. 섞이면 안 되는 것이 섞여 있으면 nil
  def sortable_records(_ids)
    listed_model.where(branch_id: session[:branch_id])
  end
end
