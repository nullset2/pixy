require "will_paginate/view_helpers/action_view"

module WillPaginate
  module ActionView
    class BootstrapLinkRenderer < LinkRenderer
      protected

      def html_container(html)
        tag(:nav, tag(:ul, html, class: "pagination"), "aria-label" => "Pagination")
      end

      def page_number(page)
        if page == current_page
          tag(:li, tag(:span, page), class: "active")
        else
          tag(:li, link(page, page, rel: rel_value(page)))
        end
      end

      def previous_or_next_page(page, text, classname, aria_label = nil)
        if page
          tag(:li, link(text, page, "aria-label" => aria_label), class: classname)
        else
          tag(:li, tag(:span, text), class: "#{classname} disabled")
        end
      end

      def gap
        tag(:li, tag(:span, "&hellip;"), class: "disabled")
      end
    end
  end
end
