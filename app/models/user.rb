class User < ApplicationRecord
  has_many :orders, dependent: :restrict_with_error
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 12, maximum: 128 }, if: -> { new_record? || !@password.nil? }

  attr_reader :password

  def password=(value)
    @password = value
    return unless value.is_a?(String) && value.length.between?(12, 128)

    salt = SecureRandom.hex(16)
    self.password_digest = "#{salt}:#{self.class.derive_password(value, salt)}"
  end

  def self.authenticate(email, password)
    return unless email.is_a?(String) && password.is_a?(String) && password.length.between?(12, 128)

    user = find_by(email: email)
    salt, expected = user&.password_digest.to_s.split(":", 2)
    derived = derive_password(password, salt || "0" * 32)
    user if expected && ActiveSupport::SecurityUtils.secure_compare(expected, derived)
  end

  def self.derive_password(password, salt)
    OpenSSL::KDF.scrypt(password, salt: salt, N: 2**15, r: 8, p: 3, length: 32).unpack1("H*")
  end
end
