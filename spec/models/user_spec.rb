require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validation" do
    let(:user) do
      described_class.new(
        email: "test@example.com",
        password: "password",
        name: "a"*12
      )
    end

    it "is valid with an email, password, and name" do
      expect(user).to be_valid
    end

    it "is invalid without email" do
      user.email = nil
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "is invalid without name" do
      user.name = nil
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("can't be blank")
    end
    it "is invalid without password" do
      user.password = nil
      expect(user).to be_invalid
      expect(user.errors[:password]).to include("can't be blank")
    end

    it "is invalid with name exceeds 13 characters" do
      user.name = "a"*13
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("is too long (maximum is 12 characters)")
    end
  end
end
