RSpec.shared_examples "unauthorized request" do
  it "401コードとエラーメッセージを返すこと" do
    subject
    expect(response).to have_http_status(:unauthorized)

    body = JSON.parse(response.body)
    expect(body["error"]).to eq("user is unauthorized")
  end
end
