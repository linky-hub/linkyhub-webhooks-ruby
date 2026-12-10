# Linky Hub webhooks for Ruby

Verify [Linky Hub](https://linkyhub.net) webhook deliveries. Linky Hub signs with [Standard Webhooks](https://www.standardwebhooks.com): this gem checks the `webhook-signature` (HMAC-SHA256), rejects timestamps more than 5 minutes off, and accepts either signature while a secret is being rotated. No dependencies. Ruby 3.1+.

```bash
gem install linkyhub-webhooks
```

```ruby
require "linkyhub/webhooks"

WEBHOOK = LinkyHub::Webhooks::Webhook.new(ENV.fetch("LINKYHUB_WEBHOOK_SECRET")) # whsec_...

# Rails
class LinkyhubWebhooksController < ActionController::API
  def create
    event = WEBHOOK.verify(request.raw_post, request.headers.env) # the raw body, not parsed params
    # Deliveries can repeat: skip an event["id"] you have already handled.
    FulfilJob.perform_later(event["data"]["orderId"], event.dig("creator", "id")) if event["type"] == "order.paid"
    head :ok
  rescue LinkyHub::Webhooks::VerificationError
    head :bad_request
  end
end
```

Headers may be a plain hash in any case (`"webhook-id"`) or a Rack env (`HTTP_WEBHOOK_ID`). The envelope is `{id, type, timestamp, instance_id, actor, idempotency_key, data, creator: {id}}`; see [Webhooks](https://linkyhub.net/docs/webhooks).

To call the API, use the SDK: [`linkyhub`](https://github.com/linky-hub/linkyhub-ruby).

## Tests

`testdata/webhook-vectors.json` holds test vectors shared by the Python, Go, PHP and Ruby packages. `bundle install && bundle exec rake`

## License

MIT
