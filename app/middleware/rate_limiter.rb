class RateLimiter
  WINDOW_SIZE = 60 # seconds
  MAX_REQUESTS = 5

  def initialize(app)
    @app = app
    @store = {}
  end

  def call(env)
    request = Rack::Request.new(env)
    ip = request.ip
    now = Time.now.to_i

    @store[ip] ||= []

    # remove old timestamps
    @store[ip].select! { |timestamp| now - timestamp < WINDOW_SIZE }

    if @store[ip].size >= MAX_REQUESTS
      return [
        429,
        { "Content-Type" => "application/json" },
        [{ message: "Too many requests. Try again later." }.to_json]
      ]
    end

    @store[ip] << now

    @app.call(env)
  end
end