module Oops
  # The file next to a session log that says its tab is paused.
  module PauseFlag
    def self.path(log_path) = "#{log_path}.paused"

    def self.set?(log_path) = File.exist?(path(log_path))
  end
end
