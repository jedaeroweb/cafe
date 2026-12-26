# Set the host name for URL creation
SitemapGenerator::Sitemap.default_host = ENV.fetch("SITE_URL", "https://cafe.jedaeroweb.co.kr")

# "/" 는 아래에서 직접 넣는다. DEMO=true 가 아니면 로그인 화면으로 리다이렉트되므로 넣지 않는다
SitemapGenerator::Sitemap.include_root = false

SitemapGenerator::Sitemap.create do
  paths = [new_user_session_path, new_user_registration_path]
  paths = [root_path, manual_path, faqs_path] + paths if DemoHelper.demo?

  paths.each do |path|
    urls = I18n.available_locales.to_h do |locale|
      [locale, locale == I18n.default_locale ? path : "#{path}?locale=#{locale}"]
    end
    alternates = urls.map { |locale, url| { href: "#{SitemapGenerator::Sitemap.default_host}#{url}", lang: locale.to_s } }

    urls.each_value { |url| add url, changefreq: 'monthly', alternates: alternates }
  end
end
