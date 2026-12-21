module SeoHelper
  # 검색엔진과 링크 미리보기(카카오톡, 슬랙 등)에 쓰이는 메타 태그
  def seo_meta_tags
    display_meta_tags(
      title: t('seo.title'),
      description: t('seo.description'),
      canonical: seo_url(I18n.locale),
      alternate: seo_alternates,
      og: {
        type: 'website',
        site_name: t(:service_name),
        title: t('seo.title'),
        description: t('seo.description'),
        url: seo_url(I18n.locale),
        image: "#{request.base_url}/og-image.png",
        locale: { 'ko' => 'ko_KR', 'en' => 'en_US', 'ja' => 'ja_JP', 'zh-CN' => 'zh_CN' }[I18n.locale.to_s]
      },
      twitter: { card: 'summary_large_image' }
    )
  end

  private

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
