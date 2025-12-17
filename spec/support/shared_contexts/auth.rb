RSpec.shared_context "with signed in user" do
  let(:user) { FactoryBot.create(:user, name: "tester") }

  before do
    allow_any_instance_of(ApplicationController)
      .to receive(:current_user)
            .and_return(user)
  end
end
