class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable

    enum :role, {
      customer: 0,
      employee: 1,
      admin: 2
    }

    has_one :cart, dependent: :destroy
    has_one :company_profile, dependent: :destroy
    has_many :quotes, dependent: :destroy
    has_many :orders, dependent: :destroy

    validates :role, presence: true
    validates :company_identifier, uniqueness: true, allow_blank: true
end
