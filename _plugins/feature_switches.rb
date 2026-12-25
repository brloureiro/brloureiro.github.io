# Honour the `blog.enabled` switch in _config.yml.
# When a feature is off, its pages are dropped before anything is written,
# so nothing about it reaches the published site.
#
# Pages that belong to the blog carry `feature: blog` in their front matter.

Jekyll::Hooks.register :site, :post_read do |site|
  blog_on = site.config.dig("blog", "enabled") == true

  unless blog_on
    site.posts.docs.clear
    site.pages.reject! { |p| p.data["feature"] == "blog" }
  end
end
