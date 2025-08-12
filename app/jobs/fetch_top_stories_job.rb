class FetchStoriesJob
  include SuckerPunch::Job

  def perform
    # Skip broadcast if no active connections
    unless ActionCable.server.connections.any?
      puts("[FetchStoriesJob] No active connections. Skipping broadcast.")
      return
    end

    stories = StoriesFetcherService.new.call
    return if stories.empty?

    ActionCable.server.broadcast("stories_channel", { stories: stories })
  rescue StandardError => e
    puts("[FetchStoriesJob] Error: #{e.class} #{e.message}")
    raise
  end
end
