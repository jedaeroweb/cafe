class UserAbility
  include CanCan::Ability

  def initialize(user)
    cannot :manage, :all
    if user
      can :read, Order, branch_id: user.branch_id
      can :create, [Order]
      if user.admin?
        can :manage, :all
      end
    end
  end
end
