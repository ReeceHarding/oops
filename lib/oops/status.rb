require_relative "pause_flag"

module Oops
  # `oops status`: one word on stdout. "recording" exits 0; "paused" and "off"
  # (this shell is not recorded, or its log is gone) exit 1 without a message,
  # so a prompt can call it. exe/oops loads this file alone, so it must not
  # come to need the rest of oops.
  module Status
    def self.report(env:, stdout:)
      path = env["OOPS_SESSION"].to_s
      word = if path.empty? || !File.file?(path) then "off"
             elsif PauseFlag.set?(path) then "paused"
             else "recording"
             end
      stdout.puts word
      word == "recording" ? 0 : 1
    end
  end
end
