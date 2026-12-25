module AvatarsHelper
  def avatar_image(user, style: :thumbnail)
    url = user&.avatar&.url(style)
    return content_tag(:span, "", class: "avatar-placeholder", "aria-label": "No avatar") if url.blank?

    image_tag url, class: "avatar-image", alt: user.name.to_s
  end
end
