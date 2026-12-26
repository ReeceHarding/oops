require "test_helper"
require "rbconfig"

class StatusLoadTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  EXE = File.join(ROOT, "exe/oops")
  # Runs exe/oops in a fresh Ruby and reports on stderr what it loaded.
  PROBE = <<~RUBY.freeze
    before = $LOADED_FEATURES.dup
    exe = ARGV.shift
    at_exit { warn($LOADED_FEATURES - before) }
    load exe
  RUBY

  def setup
    @dir = Dir.mktmpdir
    @session = File.join(@dir, "session.jsonl")
    File.write(@session, "")
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def test_status_loads_only_what_it_uses
    needed = %w[pause_flag status].map { |name| File.join(ROOT, "lib/oops/#{name}.rb") }
    assert_equal ["recording\n", 0, needed], probe("status")
    File.write("#{@session}.paused", "")
    assert_equal ["paused\n", 1, needed], probe("status")
    assert_equal ["off\n", 1, needed], probe("status", session: "")
  end

  def test_record_loads_everything_at_the_start
    out, status, loaded = probe("record", "true")
    assert_equal ["", 0], [out, status]
    everything = Dir[File.join(ROOT, "lib/oops/*.rb")] - [File.join(ROOT, "lib/oops/version.rb")]
    assert_empty everything - loaded
  end

  private

  def probe(*argv, session: @session)
    env = { "OOPS_SESSION" => session, "OOPS_TTY" => nil, "XDG_STATE_HOME" => @dir, "XDG_CONFIG_HOME" => @dir }
    errors = File.join(@dir, "stderr")
    out = IO.popen(env, [RbConfig.ruby, "-e", PROBE, EXE, *argv], in: File::NULL, err: errors, &:read)
    [out, Process.last_status.exitstatus, File.readlines(errors, chomp: true).sort]
  end
end
