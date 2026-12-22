class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :omniauthable, :confirmable, :lockable, :timeoutable, :trackable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :lockable, :timeoutable, :trackable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  has_many :trips, dependent: :destroy
  has_many :alerts, dependent: :destroy

  validates :name, presence: true
  validates :role, inclusion: { in: %w[user admin] }
  validate :password_complexity

  def self.from_omniauth(auth)
    user = find_by(provider: auth.provider, uid: auth.uid)
    if user
      return user
    end

    email = auth.info.email&.downcase
    user = find_by(email: email) if email.present?

    if user
      user.update(provider: auth.provider, uid: auth.uid, avatar_url: user.avatar_url.presence || auth.info.image)
      user.confirm unless user.confirmed?
      return user
    end

    create do |new_user|
      new_user.provider = auth.provider
      new_user.uid = auth.uid
      new_user.email = email
      new_user.name = auth.info.name.presence || email&.split("@")&.first || "Traveler"
      new_user.avatar_url = auth.info.image
      new_user.password = "#{Devise.friendly_token(20)}Aa1!"
      new_user.role = "user"
      new_user.skip_confirmation!
    end
  end

  def admin?
    role == "admin"
  end

  def formatted_preferences
    travel_preference.presence || "Budget-conscious"
  end

  private

  def password_complexity
    return if password.blank?

    unless password.match?(/(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9])/)
      errors.add(:password, "must include at least one uppercase letter, one lowercase letter, one digit, and one special character")
    end
  end
end
