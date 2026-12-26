class AccountCategory < ApplicationRecord
  translates :title
  validates_presence_of :title
end
