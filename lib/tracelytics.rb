require 'net/http'
require 'uri'
require 'json'

module Tracelytics
  class Client
    attr_accessor :dsn, :endpoint, :environment, :release, :enabled

    def initialize(dsn:, endpoint: 'http://localhost:8080/api/v1/store', environment: 'production', release: '1.0.0', enabled: true)
      @dsn = dsn
      @endpoint = endpoint
      @environment = environment
      @release = release
      @enabled = enabled
    end

    def capture_exception(exception, request_context = {})
      return nil if !@enabled || @dsn.nil? || @dsn.empty?

      begin
        frames = []
        if exception.backtrace
          exception.backtrace.each do |line|
            parts = line.split(':')
            frames << {
              file: File.basename(parts[0] || 'unknown'),
              abs_path: parts[0] || '',
              line: (parts[1] || 0).to_i,
              function: parts[2] || 'unknown'
            }
          end
        end

        culprit = frames.first ? "#{frames.first[:file]}:#{frames.first[:line]}" : "app.rb:1"

        payload = {
          title: "#{exception.class.name}: #{exception.message}",
          culprit: culprit,
          severity: 'critical',
          type: 'error',
          environment: @environment,
          release: @release,
          timestamp: Time.now.utc.iso8601,
          stacktrace: { frames: frames },
          request_context: request_context,
          tags: { platform: 'ruby-rails', ruby_version: RUBY_VERSION }
        }

        uri = URI.parse(@endpoint)
        http = Net::HTTP.new(uri.host, uri.port)
        http.open_timeout = 2
        http.read_timeout = 2

        request = Net::HTTP::Post.new(uri.request_uri, {
          'Content-Type' => 'application/json',
          'Authorization' => "Bearer #{@dsn}",
          'X-Tracelytics-SDK' => 'tracelytics-ruby/1.0.0'
        })
        request.body = payload.to_json

        response = http.request(request)
        if response.code.to_i == 201
          data = JSON.parse(response.body)
          return data.dig('data', 'event_id')
        end
      rescue => e
        warn "[Tracelytics SDK Exception Report Failed] #{e.message}"
      end
      nil
    end
  end
end
