# Security headers configuration
Rails.application.config.middleware.use Rack::Protection

# Content Security Policy
Rails.application.config.content_security_policy do |policy|
  policy.default_src :self, :https
  policy.font_src    :self, :https, :data
  policy.img_src     :self, :https, :data
  policy.object_src  :none
  policy.script_src  :self, :https
  policy.style_src   :self, :https
end

# Force SSL in production
if Rails.env.production?
  Rails.application.config.force_ssl = true
end
