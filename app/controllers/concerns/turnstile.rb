require 'net/http'

# Cloudflare Turnstile 로봇 차단. TURNSTILE_SITE_KEY 가 설정된 서버에서만 동작한다
module Turnstile
  extend ActiveSupport::Concern

  VERIFY_URL = URI('https://challenges.cloudflare.com/turnstile/v0/siteverify').freeze

  included { helper_method :turnstile_site_key }

  private

  def turnstile_site_key
    ENV['TURNSTILE_SITE_KEY'].presence
  end

  def verify_turnstile
    return true unless turnstile_site_key

    token = params['cf-turnstile-response'].to_s
    return false if token.blank?

    request_body = URI.encode_www_form(secret: ENV['TURNSTILE_SECRET_KEY'], response: token, remoteip: request.remote_ip)
    response = Net::HTTP.start(VERIFY_URL.host, VERIFY_URL.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
      http.post(VERIFY_URL.path, request_body, 'Content-Type' => 'application/x-www-form-urlencoded')
    end
    result = JSON.parse(response.body)
    Rails.logger.warn("Turnstile 거부: #{result['error-codes']}") unless result['success'] == true
    result['success'] == true
  rescue SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, JSON::ParserError => e
    # 확인할 수 없으면 통과시키지 않는다
    Rails.logger.error("Turnstile 확인 실패: #{e.class} #{e.message}")
    false
  end
end
