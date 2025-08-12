require "httparty"

class StoriesFetcherService
  TIMEOUT = 10
  MAX_WORKERS = 5
  STORIES_LIMIT = 15

  def call
    top_response = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/topstories.json", timeout: TIMEOUT)
    return [] unless top_response.success? && top_response.headers["content-type"]&.start_with?("application/json")

    ids = Array(top_response.parsed_response)[0...STORIES_LIMIT]
    return [] if ids.empty?

    queue = Queue.new
    ids.each { |id| queue << id }

    results = {}
    mutex = Mutex.new

    workers = MAX_WORKERS.times.map do
      Thread.new do
        loop do
          begin
            id = queue.pop(true)
          rescue ThreadError
            break
          end

          item_response = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/item/#{id}.json", timeout: TIMEOUT)
          next unless item_response.success? && item_response.headers["content-type"]&.start_with?("application/json")

          parsed = item_response.parsed_response

          mutex.synchronize { results[id] = parsed }
        end
      end
    end

    workers.each(&:join)

    ids.map { |id| results[id] }.compact.sort_by { |result| -result["time"] }
  end
end
