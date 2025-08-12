require "httparty"

class StoriesController < ApplicationController
  def index
    stories = StoriesFetcherService.new.call

    ActionCable.server.broadcast("stories_channel", { stories: stories })

    render json: { stories: stories }
  rescue StandardError => e
    puts("An error occurred during top stories: #{e.message}")
    render json: { error: "Erro ao obter as histórias" }, status: :internal_server_error
  end

  def search
    query = params[:query]
    if !query || query.empty?
      render json: { error: "Query não informada" }, status: :bad_request
      return
    end

    begin
      search_request = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/newstories.json")

      if search_request.success? && search_request.headers["content-type"].starts_with?("application/json")
        story_ids = search_request.parsed_response
        mapped_stories = []

        mutex = Mutex.new
        threads = story_ids.map do |id|
          Thread.new do
            story_request = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/item/#{id}.json")
            parsed_response = story_request.parsed_response

            mutex.lock
            begin
              if story_request.success? && story_request.headers["content-type"].starts_with?("application/json")
                mapped_stories << parsed_response
              end
            ensure
              mutex.unlock
            end
          end
        end

        threads.each(&:join)

        filtered_stories = mapped_stories.select do |story|
          story["title"]&.downcase&.include?(query.downcase)
        end.compact

        ordered_stories = filtered_stories.sort_by { |story| -story["time"] }

        render json: { stories: ordered_stories }
      else
        render json: { error: "Erro ao obter as histórias" }, status: :service_unavailable
      end

    rescue StandardError => e
      puts("An error occurred during search: #{e.message}")
      render json: { error: "Erro ao obter as histórias" }, status: :internal_server_error
    end
  end

  def show_with_comments
  id = params[:id]
  if id.nil? || id.empty?
    render json: { error: "Id não informado" }, status: :bad_request
    return
  end

  cache_key = "show_with_comments_#{id}"

  story_data = Rails.cache.fetch(cache_key, expires_in: 5.minutes) do
    begin
      story_request = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/item/#{id}.json")

      if story_request.success? && story_request.headers["content-type"].starts_with?("application/json")
        response = story_request.parsed_response
        comment_ids = response["kids"] || []
        mapped_comments = []

        mutex = Mutex.new
        threads = comment_ids.map do |kid|
          Thread.new do
            comment_request = HTTParty.get("#{AppConstants::HACKER_NEWS_BASE_URI}/item/#{kid}.json")
            comment_response = comment_request.parsed_response

            mutex.lock
            begin
              if comment_request.success? && comment_request.headers["content-type"].starts_with?("application/json")
                mapped_comments << comment_response
              end
            ensure
                mutex.unlock
            end
          end
        end

        threads.each(&:join)

        only_relevant_comments = mapped_comments.select do |comment|
          comment["text"] && comment["text"].split(" ").length > 20
        end.compact

        ordered_comments = only_relevant_comments.sort_by { |comment| -comment["time"] }

        { story: response, comments: ordered_comments }
      else
        { error: "Erro ao obter a história" }
      end
    rescue StandardError => e
      puts("An error occurred during search: #{e.message}")
      { error: "Erro ao obter a história" }
    end
  end

    if story_data && story_data[:error]
      render json: { error: story_data[:error] }, status: :service_unavailable
    elsif story_data
      render json: story_data, status: :ok
    else
      render json: { error: "Erro desconhecido" }, status: :internal_server_error
    end
  end
end
