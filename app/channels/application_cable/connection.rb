module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :connection_id

    def connect
      self.connection_id = SecureRandom.uuid
    end

    def disconnect
      # Any cleanup needed when channel has been disconnected
    end
  end
end
