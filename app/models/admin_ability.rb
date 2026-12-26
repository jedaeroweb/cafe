class AdminAbility
  include CanCan::Ability

  def initialize(admin)
    # cannot :delete 가 삭제 버튼뿐 아니라 실제 삭제(destroy)도 막게 한다
    alias_action :destroy, to: :delete
    # cannot :update 는 수정 화면(edit)과 저장(update)을 모두 막는다

    if admin
      can :read, [Order]
      if admin.role? :super_administrator
        can :manage, :all
      elsif admin.role? :administrator
        can :manage, :all
        cannot :read, [Company]
        cannot :create, [Company]
        cannot :update, [Company]
        cannot :delete, [Company]
      elsif admin.role? :sub_administrator
        can :manage, :all
        cannot :read, [Company]
        cannot :create, [Company, Branch]
        cannot :update, [Company, Branch]
        cannot :delete, [Company, Branch]
      elsif admin.role? :operator
        can :manage, :all
        cannot :read, [Branch, UserAdmin]
        cannot :create, [Branch, UserAdmin, Group, ProductCategory]
        cannot :update, [Branch, UserAdmin, Group, ProductCategory]
        cannot :delete, [Branch, UserAdmin, Group, ProductCategory]
      elsif admin.role? :sub_operator
        can :manage, :all
        cannot :read, [Branch, UserAdmin]
        cannot :create, [Branch, UserAdmin, Group, ProductCategory, Product]
        cannot :update, [Branch, UserAdmin, Group, ProductCategory, Product, Order]
        cannot :delete, [Branch, UserAdmin, Group, ProductCategory, Product, Order]
      elsif admin.role? :reader
        can :read, :all
        cannot :read, [Branch, UserAdmin, Group, ProductCategory]
      end
    else
      cannot :manage, :all
    end
  end
end
