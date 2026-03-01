Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(
      'http://localhost:3000',
      'http://localhost:3001',
      'http://localhost:5173',
      'http://localhost:8080',
      'http://localhost:8081',
      'http://127.0.0.1:3000',
      'http://127.0.0.1:3001',
      'http://127.0.0.1:5173',
      'http://127.0.0.1:8080',
      'http://127.0.0.1:8081',
      'https://apetify.vercel.app',
      /\Ahttp:\/\/[\w-]+\.localhost:\d+\z/,         # subdomain.localhost:port
      /\Ahttps?:\/\/[\w-]+\.apetify\.com\z/,         # *.apetify.com
      /\Ahttp:\/\/(192\.168|10\.|172\.(1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}:\d+\z/, # LAN
      /\Ahttps:\/\/[\w-]+\.vercel\.app\z/            # *.vercel.app
    )

    resource '*',
      headers: %w[
        Content-Type Authorization Accept Origin X-Requested-With
        X-Tenant-Context X-Tenant-Subdomain
        sec-ch-ua sec-ch-ua-mobile sec-ch-ua-platform User-Agent Referer
      ],
      methods: [:get, :head, :put, :patch, :post, :delete, :options],
      credentials: true,
      max_age: 86400
  end
end
