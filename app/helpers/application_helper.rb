module ApplicationHelper
  SITE_LANGUAGES = [
    { code: 'ko',    label: '한국어' },
    { code: 'en',    label: 'English' },
    { code: 'ja',    label: '日本語' },
    { code: 'zh-CN', label: '简体中文' }
  ].freeze

  def site_languages
    SITE_LANGUAGES
  end

  def current_site_language
    SITE_LANGUAGES.find { |l| l[:code] == I18n.locale.to_s } || SITE_LANGUAGES.first
  end

  def flag_icon(lang)
    tag.span(class: "flag-icon flag-#{lang[:code]}", 'aria-hidden': true)
  end

  # Lucide 아이콘 (MIT). 필요한 것만 인라인 SVG로 둔다.
  LUCIDE_ICONS = {
    sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>',
    moon: '<path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/>',
    languages: '<path d="m5 8 6 6"/><path d="m4 14 6-6 2-3"/><path d="M2 5h12"/><path d="M7 2h1"/><path d="m22 22-5-10-5 10"/><path d="M14 18h6"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    chevron_up: '<path d="m18 15-6-6-6 6"/>'
  }.freeze

  def lucide_icon(name, size: 18, css: nil)
    tag.svg(LUCIDE_ICONS.fetch(name).html_safe,
            xmlns: 'http://www.w3.org/2000/svg', width: size, height: size, viewBox: '0 0 24 24',
            fill: 'none', stroke: 'currentColor', 'stroke-width': 2, 'stroke-linecap': 'round',
            'stroke-linejoin': 'round', class: ['lucide-icon', css].compact.join(' '), 'aria-hidden': true)
  end

  def list_param(lparam)
    lparam[:controller] = nil
    lparam[:action] = nil
    lparam[:id] = nil

    return lparam
  end

  def show_param(lparam)
    return lparam
  end

  def link_to_home
    link_to('홈', root_path, :title => '홈으로')
  end

  def actionNameChange(action_name)
    case action_name
    when 'index'
      return t(:action_index)
    when 'new'
      return t(:action_new)
    when 'edit'
      return t(:action_edit)
    when 'show'
      return t(:action_show)
    else
    end
  end

  def current_controller(aa)
    if aa.include?(params[:controller])
      return 'class="current"'
    end
  end

  def display_use_trans(use)
    if use
      return t(:use)
    else
      return t(:not_use)
    end
  end

  def manage_width(model)
    if can?(:delete, model) and can?(:update, model)
      return ' style=width:170px;'
    else
      return ' style=width:90px'
    end
  end

  def get_dt_format(date)
    return I18n.l date.to_date
  end

  def user_search_type_check(type, default = false)
    if default
      match = true
    else
      match = false
    end

    if params[:search_field].present?
      if params[:search_field] == type
        match = true
      else
        match = false
      end
    end

    if match
      return 'checked="checked"'
    else
      return ''
    end
  end
end
