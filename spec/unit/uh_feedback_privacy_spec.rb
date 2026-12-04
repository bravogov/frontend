RSpec.describe "GOV.UH shared feedback privacy notice" do
  it "uses a relevant warning without inherited UK identifiers" do
    notice = I18n.t("components.feedback.dont_include_personal_info", locale: :en)

    expect(notice).to include("personal information", "passwords", "payment card details")
    expect(notice).to include("secure service")
    expect(notice).not_to include("National Insurance", "credit card")
  end
end
