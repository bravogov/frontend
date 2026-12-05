# Preserve the upstream GOV.UK component; adapt publisher identity for GOV.UH.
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
