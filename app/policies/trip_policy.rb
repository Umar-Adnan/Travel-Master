# frozen_string_literal: true

class TripPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    owner_or_admin?
  end

  def create?
    user.present?
  end

  def update?
    owner_or_admin?
  end

  def destroy?
    owner_or_admin?
  end

  def itinerary?
    owner_or_admin?
  end

  def cost_breakdown?
    owner_or_admin?
  end

  def auto_estimate?
    owner_or_admin?
  end

  def print_view?
    owner_or_admin?
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(user_id: user.id)
      end
    end
  end

  private

  def owner_or_admin?
    user.present? && (record.user_id == user.id || user.admin?)
  end
end
