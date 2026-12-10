# frozen_string_literal: true

require "json"
require "openssl"

module LinkyHub
  # Verifies Linky Hub webhook deliveries (Standard Webhooks).
  module Webhooks
    VERSION = "0.1.0"
    TOLERANCE_SECONDS = 300

    # The delivery is not authentic or is too old: answer 400 and drop it.
    class VerificationError < StandardError; end

    class Webhook
      # secret: the signing secret, whsec_...
      def initialize(secret)
        raw = secret.to_s.delete_prefix("whsec_")
        @key = raw.unpack1("m0") # strict base64
        raise ArgumentError, "Webhook secret is empty" if @key.empty?
      rescue ArgumentError
        raise ArgumentError, "Webhook secret is not valid base64"
      end

      # Checks the signature and timestamp of the raw body, then returns the parsed event (a Hash).
      # headers: any case, e.g. Rack's request.env-derived hash or { "webhook-id" => ... }.
      def verify(payload, headers, now: Time.now.to_i)
        h = headers.to_h.transform_keys { |k| k.to_s.downcase.sub(/\Ahttp_/, "").tr("_", "-") }
        id, ts, sigs = h.values_at("webhook-id", "webhook-timestamp", "webhook-signature").map(&:to_s)
        raise VerificationError, "Missing webhook-id, webhook-timestamp or webhook-signature header" if [id, ts, sigs].any?(&:empty?)
        raise VerificationError, "Invalid webhook-timestamp" unless ts.match?(/\A\d+\z/)
        raise VerificationError, "Timestamp outside the 5-minute tolerance" if (now - ts.to_i).abs > TOLERANCE_SECONDS

        expected = [OpenSSL::HMAC.digest("SHA256", @key, "#{id}.#{ts}.#{payload}")].pack("m0")
        sigs.split(" ").each do |sig|
          version, value = sig.split(",", 2)
          return JSON.parse(payload) if version == "v1" && value && OpenSSL.secure_compare(value, expected)
        end
        raise VerificationError, "No matching signature"
      end
    end

    def self.verify(payload, headers, secret, now: Time.now.to_i)
      Webhook.new(secret).verify(payload, headers, now: now)
    end
  end
end
