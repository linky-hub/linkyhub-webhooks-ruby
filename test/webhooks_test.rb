# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "linkyhub/webhooks"

class WebhooksTest < Minitest::Test
  VECTORS = JSON.parse(File.read(File.join(__dir__, "..", "testdata", "webhook-vectors.json")))

  VECTORS["cases"].each_with_index do |c, i|
    define_method("test_vector_#{i}_#{c["name"].gsub(/\W+/, "_")}") do
      headers = { "Webhook-Id" => c["id"], "Webhook-Timestamp" => c["timestamp"], "Webhook-Signature" => c["signature"] }
      if c["valid"]
        event = LinkyHub::Webhooks.verify(c["body"], headers, VECTORS["secret"], now: c["now"])
        assert_equal "order.paid", event["type"]
        assert_equal "user_1", event["creator"]["id"]
      else
        assert_raises(LinkyHub::Webhooks::VerificationError) do
          LinkyHub::Webhooks.verify(c["body"], headers, VECTORS["secret"], now: c["now"])
        end
      end
    end
  end

  def test_rack_env_headers
    c = VECTORS["cases"][0]
    env = { "HTTP_WEBHOOK_ID" => c["id"], "HTTP_WEBHOOK_TIMESTAMP" => c["timestamp"], "HTTP_WEBHOOK_SIGNATURE" => c["signature"] }
    assert LinkyHub::Webhooks.verify(c["body"], env, VECTORS["secret"], now: c["now"])
  end

  def test_bad_secret
    assert_raises(ArgumentError) { LinkyHub::Webhooks::Webhook.new("whsec_not base64!") }
  end
end
