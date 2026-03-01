module JwtHelper
  SECRET_KEY = ENV.fetch('JWT_SECRET', 'your-secret-key')
  EXPIRES_IN = ENV.fetch('JWT_EXPIRES_IN', '7d')

  def self.encode(payload)
    exp = case EXPIRES_IN
          when /(\d+)d/ then $1.to_i.days.from_now.to_i
          when /(\d+)h/ then $1.to_i.hours.from_now.to_i
          else 7.days.from_now.to_i
          end

    JWT.encode(payload.merge(exp: exp), SECRET_KEY, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, algorithm: 'HS256')
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::DecodeError, JWT::ExpiredSignature => e
    nil
  end
end
