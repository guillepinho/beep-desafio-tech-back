require "rufus-scheduler"
require_relative "../../app/jobs/fetch_top_stories_job"

unless defined?(Rails::Console) || File.split($0).last == "rake" || Rails.env.test?
  scheduler = Rufus::Scheduler.new

  scheduler.every "1m" do
    FetchStoriesJob.new.perform
  end
end
