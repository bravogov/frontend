# Adapt the upstream component's publisher identity for GOV.UH.
# Only the inherited GOV.UK publisher metadata is changed.
module UnitedHampshireCreativeWorkPublisher
  def structured_data
    super.tap do |data|
      publisher = data["publisher"]
      next unless publisher.is_a?(Hash)
      next unless publisher["name"] == "GOV.UK" && publisher["url"] == "https://www.gov.uk"

      publisher["name"] = "GOV.UH"
      publisher["url"] = Plek.new.website_root
    end
  end
end

Rails.application.config.to_prepare do
  schema = GovukPublishingComponents::Presenters::CreativeWorkSchema
  schema.prepend(UnitedHampshireCreativeWorkPublisher) unless schema.ancestors.include?(UnitedHampshireCreativeWorkPublisher)
end
