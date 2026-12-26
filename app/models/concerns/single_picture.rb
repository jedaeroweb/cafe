# 사진을 한 장만 갖는 모델. 새로 올리면 있던 사진을 바꾸고, 삭제를 고르면 지운다
module SinglePicture
  extend ActiveSupport::Concern

  class_methods do
    def accepts_picture(name)
      accepts_nested_attributes_for name, allow_destroy: true, update_only: true,
                                    reject_if: ->(attributes) { attributes['picture'].blank? && attributes['_destroy'].to_s != '1' }

      # 삭제를 고르고 새 사진도 올렸으면 새 사진으로 바꾼다
      define_method(:"#{name}_attributes=") do |attributes|
        attributes = attributes.to_h.with_indifferent_access
        attributes.delete(:_destroy) if attributes[:picture].present?
        super(attributes)
      end
    end
  end
end
