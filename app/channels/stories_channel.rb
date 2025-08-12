class StoriesChannel < ApplicationCable::Channel
  def subscribed
    stream_from "stories_channel"

    stories = StoriesFetcherService.new.call
    ActionCable.server.broadcast("stories_channel", { stories: stories })
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
