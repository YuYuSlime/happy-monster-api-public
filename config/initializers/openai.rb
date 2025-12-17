require "openai"
if Rails.env.test?
  OPENAI_CLIENT = OpenAI::Client.new(api_key: "test_api_key")
else
  OPENAI_CLIENT = OpenAI::Client.new(api_key: ENV.fetch("OPENAI_API_KEY"))
end
