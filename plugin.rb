# name: ECHO Navigation
# about: UI Modifications to bring in the ECHO nav bar system to the top of the forums
# version: 3.1.0
# authors: Nate Flood for ECHO Inc

#icons
register_svg_icon "phone" if respond_to?(:register_svg_icon)

# javascript
# The interactive header behaviour (Bootstrap dropdowns/collapse, icon swap,
# search-mode switcher) lives in assets/javascripts/discourse/initializers/echo-nav.js,
# which Discourse auto-loads. Plain register_asset JS is compiled into AMD
# modules that are never imported, so it would never run.

# stylesheet
register_asset "stylesheets/echo-nav.css"

# Cookie consent (iubenda). Every *.echocommunity.org site loads the same embed, so a
# visitor's choice (stored in a cookie on .echocommunity.org) carries across the main
# site and the forum. It must be the first script on the page and must not be delayed
# or rewritten: 'server:before-script-load' renders ahead of all of Discourse's own
# scripts. The nonce keeps it working if Discourse's content security policy is on.
# Decisions: ECHOInternational/echocommunity-privacy (private).
register_html_builder('server:before-script-load') do |controller|
	nonce = ContentSecurityPolicy.nonce_placeholder(controller.response.headers)
	%(<script type="text/javascript" src="https://embeds.iubenda.com/widgets/807699af-6db6-11ee-8bfc-5ad8d8c564c0.js" nonce="#{nonce}"></script>)
end

# custom html
register_html_builder('server:header') do |controller|
	Rails.cache.fetch("header_#{I18n.locale}", expires_in: 1.day) do
		newheader = "<div class='echocommunity_core'>"
		begin
			newheader += URI.open("https://www.echocommunity.org/#{I18n.locale}/remote/header", :read_timeout => 10).read
			newheader += URI.open("https://www.echocommunity.org/#{I18n.locale}/remote/navigation", :read_timeout => 10).read
			newheader += URI.open("https://www.echocommunity.org/#{I18n.locale}/remote/language", :read_timeout => 10).read
		rescue OpenURI::HTTPError => e
			newheader += "An Error Occurred: " + e.message
		end
		newheader += "</div>"
		newheader
	end
end

register_html_builder('server:before-body-close') do |controller|
	Rails.cache.fetch("footer_#{I18n.locale}", expires_in: 1.day) do
		newfooter = "<div class='echocommunity_core'><div class='container-fluid'>"
		begin
			newfooter += URI.open("https://www.echocommunity.org/#{I18n.locale}/remote/footer", :read_timeout => 10).read
		rescue OpenURI::HTTPError => e
			newfooter += "An Error Occurred: " + e.message
		end
		newfooter += "</div></div>"
		newfooter
	end
end
