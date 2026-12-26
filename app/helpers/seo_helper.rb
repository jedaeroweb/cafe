module SeoHelper
  SOURCE_URL = 'https://github.com/jedaeroweb/cafe'.freeze

  # DEMO=true 일 때 화면마다 다른 검색용 문구 (config/locales 의 seo.demo.*). 나머지는 첫 화면과 같다
  DEMO_PAGES = { 'users/sessions' => 'login', 'faqs' => 'faq', 'manuals' => 'manual' }.freeze

  # DEMO=true 이면 무료 프로그램을 알리는 문구를 쓴다
  def seo_text(field)
    page = seo_signup_page? ? 'signup' : (DEMO_PAGES[controller_path] if demo?)
    t(['seo', ('demo' if demo?), page, field].compact.join('.'))
  end

  # 검색엔진과 링크 미리보기(카카오톡, 슬랙 등)에 쓰이는 메타 태그
  def seo_meta_tags
    display_meta_tags(
      title: seo_text(:title),
      description: seo_text(:description),
      canonical: seo_url(I18n.locale),
      alternate: seo_alternates,
      noindex: controller_path == 'users/passwords',
      og: {
        type: 'website',
        site_name: t(:service_name),
        title: seo_text(:title),
        description: seo_text(:description),
        url: seo_url(I18n.locale),
        image: "#{request.base_url}/og-image.png",
        locale: { 'ko' => 'ko_KR', 'en' => 'en_US', 'ja' => 'ja_JP', 'zh-CN' => 'zh_CN' }[I18n.locale.to_s]
      },
      twitter: { card: 'summary_large_image' }
    )
  end

  # 무료 소프트웨어라는 것을 검색엔진에 알리는 구조화 데이터 (안내 화면)
  def software_json_ld
    json_ld(
      '@type': 'SoftwareApplication',
      name: t(:service_name),
      description: seo_text(:description),
      url: seo_url(I18n.locale),
      image: "#{request.base_url}/og-image.png",
      applicationCategory: 'BusinessApplication',
      operatingSystem: 'Web',
      inLanguage: I18n.available_locales.map(&:to_s),
      isAccessibleForFree: true,
      featureList: t('intro.features').values.pluck(:title),
      sameAs: SOURCE_URL,
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'KRW' }
    )
  end

  # faqs: [{ q: 질문, a: 답 }]
  def faq_json_ld(faqs)
    json_ld('@type': 'FAQPage', inLanguage: I18n.locale,
            mainEntity: faqs.map { |faq| { '@type': 'Question', name: faq[:q], acceptedAnswer: { '@type': 'Answer', text: faq[:a] } } })
  end

  private

  def json_ld(data)
    tag.script(raw(json_escape({ '@context': 'https://schema.org' }.merge(data).to_json)), type: 'application/ld+json')
  end

  def seo_signup_page?
    controller_path == 'users/registrations' && %w[new create].include?(action_name)
  end

  # 기본 언어는 locale 파라미터가 없는 주소를 대표 주소로 쓴다
  def seo_url(locale)
    url = "#{request.base_url}#{request.path}"
    locale.to_sym == I18n.default_locale ? url : "#{url}?locale=#{locale}"
  end

  def seo_alternates
    I18n.available_locales.to_h { |locale| [locale.to_s, seo_url(locale)] }
        .merge('x-default' => seo_url(I18n.default_locale))
  end
end
